#include "ATQoSCompatibility.h"

#include <errno.h>
#include <stdlib.h>
#include <sys/resource.h>

#if defined(__APPLE__)
#include <dispatch/dispatch.h>
#include <mach/mach.h>
#include <mach/thread_policy.h>
#endif

typedef struct ATThreadQoSEntry {
    pthread_t thread;
    qos_class_t baseQoS;
    int baseRelPri;
    qos_class_t effectiveQoS;
    int effectiveRelPri;
    struct ATThreadQoSEntry *next;
} ATThreadQoSEntry;

typedef struct ATAttrQoSEntry {
    const void *attrKey;
    qos_class_t qosClass;
    int relPri;
    struct ATAttrQoSEntry *next;
} ATAttrQoSEntry;

struct pthread_override_s {
    pthread_t target;
    qos_class_t qosClass;
    int relPri;
    struct pthread_override_s *next;
};

static pthread_mutex_t gATQoSMutex = PTHREAD_MUTEX_INITIALIZER;
static pthread_once_t gATQoSKeyOnce = PTHREAD_ONCE_INIT;
static pthread_key_t gATQoSTSDKey;

static ATThreadQoSEntry *gATThreadQoSList = NULL;
static ATAttrQoSEntry *gATAttrQoSList = NULL;
static ATAttrQoSEntry *gATSpawnAttrQoSList = NULL;
static struct pthread_override_s *gATOverridesList = NULL;

bool ATQoSIsValidClass(qos_class_t qosClass)
{
    switch (qosClass) {
        case QOS_CLASS_USER_INTERACTIVE:
        case QOS_CLASS_USER_INITIATED:
        case QOS_CLASS_DEFAULT:
        case QOS_CLASS_UTILITY:
        case QOS_CLASS_BACKGROUND:
            return true;
        default:
            return false;
    }
}

bool ATQoSIsValidRelativePriority(int relativePriority)
{
    return relativePriority >= QOS_MIN_RELATIVE_PRIORITY && relativePriority <= 0;
}

int ATQoSClassRank(qos_class_t qosClass)
{
    switch (qosClass) {
        case QOS_CLASS_USER_INTERACTIVE: return 5;
        case QOS_CLASS_USER_INITIATED:   return 4;
        case QOS_CLASS_DEFAULT:          return 3;
        case QOS_CLASS_UTILITY:          return 2;
        case QOS_CLASS_BACKGROUND:       return 1;
        default:                         return 0;
    }
}

long ATDispatchMapQoSToGlobalPriority(qos_class_t qosClass)
{
    switch (qosClass) {
        case QOS_CLASS_USER_INTERACTIVE:
        case QOS_CLASS_USER_INITIATED:
            return 2; /* DISPATCH_QUEUE_PRIORITY_HIGH */
        case QOS_CLASS_DEFAULT:
        case QOS_CLASS_UNSPECIFIED:
            return 0; /* DISPATCH_QUEUE_PRIORITY_DEFAULT */
        case QOS_CLASS_UTILITY:
            return -2; /* DISPATCH_QUEUE_PRIORITY_LOW */
        case QOS_CLASS_BACKGROUND:
            return INT16_MIN; /* DISPATCH_QUEUE_PRIORITY_BACKGROUND */
        default:
            return 0;
    }
}

qos_class_t ATDispatchMapGlobalPriorityToQoS(long priority)
{
    if (priority == 2) {
        return QOS_CLASS_USER_INITIATED;
    }
    if (priority == 0) {
        return QOS_CLASS_DEFAULT;
    }
    if (priority == -2) {
        return QOS_CLASS_UTILITY;
    }
    if (priority == INT16_MIN) {
        return QOS_CLASS_BACKGROUND;
    }
    if (ATQoSIsValidClass((qos_class_t)priority)) {
        return (qos_class_t)priority;
    }
    return QOS_CLASS_UNSPECIFIED;
}

static void ATThreadQoSDestructor(void *ptr)
{
    ATThreadQoSEntry *entry = (ATThreadQoSEntry *)ptr;
    if (entry == NULL) {
        return;
    }
    pthread_mutex_lock(&gATQoSMutex);
    ATThreadQoSEntry **cur = &gATThreadQoSList;
    while (*cur != NULL) {
        if (*cur == entry) {
            *cur = entry->next;
            break;
        }
        cur = &(*cur)->next;
    }
    pthread_mutex_unlock(&gATQoSMutex);
    free(entry);
}

static void ATQoSInitKey(void)
{
    (void)pthread_key_create(&gATQoSTSDKey, ATThreadQoSDestructor);
}

static ATThreadQoSEntry *ATFindOrCreateThreadEntryLocked(pthread_t thread, bool registerTSD)
{
    ATThreadQoSEntry *entry = gATThreadQoSList;
    while (entry != NULL) {
        if (pthread_equal(entry->thread, thread)) {
            return entry;
        }
        entry = entry->next;
    }
    entry = (ATThreadQoSEntry *)calloc(1, sizeof(*entry));
    if (entry == NULL) {
        return NULL;
    }
    entry->thread = thread;
    entry->baseQoS = QOS_CLASS_DEFAULT;
    entry->baseRelPri = 0;
    entry->effectiveQoS = QOS_CLASS_DEFAULT;
    entry->effectiveRelPri = 0;
    entry->next = gATThreadQoSList;
    gATThreadQoSList = entry;
    if (registerTSD) {
        pthread_setspecific(gATQoSTSDKey, entry);
    }
    return entry;
}

static void ATApplySchedulingHint(qos_class_t qosClass, int relPri)
{
#if defined(__APPLE__) && defined(PRIO_DARWIN_THREAD) && defined(PRIO_DARWIN_BG)
    if (qosClass == QOS_CLASS_BACKGROUND) {
        (void)setpriority(PRIO_DARWIN_THREAD, 0, PRIO_DARWIN_BG);
    } else {
        (void)setpriority(PRIO_DARWIN_THREAD, 0, 0);
    }
    thread_precedence_policy_data_t policy;
    switch (qosClass) {
        case QOS_CLASS_USER_INTERACTIVE: policy.importance = 31 + relPri; break;
        case QOS_CLASS_USER_INITIATED:   policy.importance = 15 + relPri; break;
        case QOS_CLASS_DEFAULT:          policy.importance = 0 + relPri;  break;
        case QOS_CLASS_UTILITY:          policy.importance = -15 + relPri; break;
        case QOS_CLASS_BACKGROUND:       policy.importance = -31; break;
        default:                         policy.importance = 0; break;
    }
    (void)thread_policy_set(mach_thread_self(),
                            THREAD_PRECEDENCE_POLICY,
                            (thread_policy_t)&policy,
                            THREAD_PRECEDENCE_POLICY_COUNT);
#else
    (void)qosClass;
    (void)relPri;
#endif
}

static void ATRecomputeEffectiveQoSLocked(ATThreadQoSEntry *entry)
{
    bool hasOverride = false;
    qos_class_t bestQoS = entry->baseQoS;
    int bestRelPri = entry->baseRelPri;
    int bestRank = -1;

    struct pthread_override_s *ov = gATOverridesList;
    while (ov != NULL) {
        if (pthread_equal(ov->target, entry->thread)) {
            int rank = ATQoSClassRank(ov->qosClass);
            if (!hasOverride || rank > bestRank || (rank == bestRank && ov->relPri > bestRelPri)) {
                bestQoS = ov->qosClass;
                bestRelPri = ov->relPri;
                bestRank = rank;
                hasOverride = true;
            }
        }
        ov = ov->next;
    }

    if (hasOverride) {
        entry->effectiveQoS = bestQoS;
        entry->effectiveRelPri = bestRelPri;
    } else {
        entry->effectiveQoS = entry->baseQoS;
        entry->effectiveRelPri = entry->baseRelPri;
    }
}

qos_class_t qos_class_main(void)
{
    return QOS_CLASS_USER_INTERACTIVE;
}

qos_class_t qos_class_self(void)
{
    pthread_once(&gATQoSKeyOnce, ATQoSInitKey);
    ATThreadQoSEntry *entry = (ATThreadQoSEntry *)pthread_getspecific(gATQoSTSDKey);
    if (entry != NULL) {
        pthread_mutex_lock(&gATQoSMutex);
        qos_class_t qos = entry->effectiveQoS;
        pthread_mutex_unlock(&gATQoSMutex);
        return qos;
    }
#if defined(__APPLE__)
    if (pthread_main_np() != 0) {
        return qos_class_main();
    }
#endif
    return QOS_CLASS_DEFAULT;
}

static int ATSetAttrQoS(ATAttrQoSEntry **head, const void *key, qos_class_t qosClass, int relPri)
{
    if (key == NULL) {
        return EINVAL;
    }
    pthread_mutex_lock(&gATQoSMutex);
    ATAttrQoSEntry *entry = *head;
    while (entry != NULL) {
        if (entry->attrKey == key) {
            entry->qosClass = qosClass;
            entry->relPri = relPri;
            pthread_mutex_unlock(&gATQoSMutex);
            return 0;
        }
        entry = entry->next;
    }
    entry = (ATAttrQoSEntry *)malloc(sizeof(*entry));
    if (entry == NULL) {
        pthread_mutex_unlock(&gATQoSMutex);
        return ENOMEM;
    }
    entry->attrKey = key;
    entry->qosClass = qosClass;
    entry->relPri = relPri;
    entry->next = *head;
    *head = entry;
    pthread_mutex_unlock(&gATQoSMutex);
    return 0;
}

static int ATGetAttrQoS(ATAttrQoSEntry *head,
                        const void *key,
                        qos_class_t *outQoS,
                        int *outRelPri)
{
    if (key == NULL) {
        return EINVAL;
    }
    qos_class_t qos = QOS_CLASS_UNSPECIFIED;
    int relPri = 0;

    pthread_mutex_lock(&gATQoSMutex);
    ATAttrQoSEntry *entry = head;
    while (entry != NULL) {
        if (entry->attrKey == key) {
            qos = entry->qosClass;
            relPri = entry->relPri;
            break;
        }
        entry = entry->next;
    }
    pthread_mutex_unlock(&gATQoSMutex);

    if (outQoS != NULL) {
        *outQoS = qos;
    }
    if (outRelPri != NULL) {
        *outRelPri = relPri;
    }
    return 0;
}

int pthread_attr_set_qos_class_np(pthread_attr_t *attr,
                                  qos_class_t qos_class,
                                  int relative_priority)
{
    if (attr == NULL || !ATQoSIsValidClass(qos_class) || !ATQoSIsValidRelativePriority(relative_priority)) {
        return EINVAL;
    }
    return ATSetAttrQoS(&gATAttrQoSList, attr, qos_class, relative_priority);
}

int pthread_attr_get_qos_class_np(pthread_attr_t * restrict attr,
                                  qos_class_t * restrict qos_class,
                                  int * restrict relative_priority)
{
    return ATGetAttrQoS(gATAttrQoSList, attr, qos_class, relative_priority);
}

int pthread_set_qos_class_self_np(qos_class_t qos_class, int relative_priority)
{
    if (!ATQoSIsValidClass(qos_class) || !ATQoSIsValidRelativePriority(relative_priority)) {
        return EINVAL;
    }
    pthread_once(&gATQoSKeyOnce, ATQoSInitKey);
    pthread_mutex_lock(&gATQoSMutex);
    ATThreadQoSEntry *entry = ATFindOrCreateThreadEntryLocked(pthread_self(), true);
    if (entry == NULL) {
        pthread_mutex_unlock(&gATQoSMutex);
        return ENOMEM;
    }
    entry->baseQoS = qos_class;
    entry->baseRelPri = relative_priority;
    ATRecomputeEffectiveQoSLocked(entry);
    qos_class_t effectiveQoS = entry->effectiveQoS;
    int effectiveRelPri = entry->effectiveRelPri;
    pthread_mutex_unlock(&gATQoSMutex);

    ATApplySchedulingHint(effectiveQoS, effectiveRelPri);
    return 0;
}

int pthread_set_qos_class_np(pthread_t thread,
                             qos_class_t qos_class,
                             int relative_priority)
{
    if (!ATQoSIsValidClass(qos_class) || !ATQoSIsValidRelativePriority(relative_priority)) {
        return EINVAL;
    }
    if (pthread_equal(thread, pthread_self())) {
        return pthread_set_qos_class_self_np(qos_class, relative_priority);
    }
    pthread_once(&gATQoSKeyOnce, ATQoSInitKey);
    pthread_mutex_lock(&gATQoSMutex);
    ATThreadQoSEntry *entry = ATFindOrCreateThreadEntryLocked(thread, false);
    if (entry == NULL) {
        pthread_mutex_unlock(&gATQoSMutex);
        return ENOMEM;
    }
    entry->baseQoS = qos_class;
    entry->baseRelPri = relative_priority;
    ATRecomputeEffectiveQoSLocked(entry);
    pthread_mutex_unlock(&gATQoSMutex);
    return 0;
}

int pthread_get_qos_class_np(pthread_t thread,
                             qos_class_t * restrict qos_class,
                             int * restrict relative_priority)
{
    pthread_once(&gATQoSKeyOnce, ATQoSInitKey);
    qos_class_t qos = QOS_CLASS_DEFAULT;
    int relPri = 0;

    pthread_mutex_lock(&gATQoSMutex);
    ATThreadQoSEntry *entry = gATThreadQoSList;
    while (entry != NULL) {
        if (pthread_equal(entry->thread, thread)) {
            qos = entry->effectiveQoS;
            relPri = entry->effectiveRelPri;
            break;
        }
        entry = entry->next;
    }
    pthread_mutex_unlock(&gATQoSMutex);

    if (qos_class != NULL) {
        *qos_class = qos;
    }
    if (relative_priority != NULL) {
        *relative_priority = relPri;
    }
    return 0;
}

pthread_override_t pthread_override_qos_class_start_np(pthread_t thread,
                                                       qos_class_t qos_class,
                                                       int relative_priority)
{
    if (!ATQoSIsValidClass(qos_class) || !ATQoSIsValidRelativePriority(relative_priority)) {
        return NULL;
    }
    struct pthread_override_s *ov = (struct pthread_override_s *)malloc(sizeof(*ov));
    if (ov == NULL) {
        return NULL;
    }
    ov->target = thread;
    ov->qosClass = qos_class;
    ov->relPri = relative_priority;

    pthread_once(&gATQoSKeyOnce, ATQoSInitKey);
    pthread_mutex_lock(&gATQoSMutex);
    ov->next = gATOverridesList;
    gATOverridesList = ov;
    ATThreadQoSEntry *entry = ATFindOrCreateThreadEntryLocked(thread, false);
    qos_class_t effectiveQoS = qos_class;
    int effectiveRelPri = relative_priority;
    if (entry != NULL) {
        ATRecomputeEffectiveQoSLocked(entry);
        effectiveQoS = entry->effectiveQoS;
        effectiveRelPri = entry->effectiveRelPri;
    }
    pthread_mutex_unlock(&gATQoSMutex);

    if (pthread_equal(thread, pthread_self())) {
        ATApplySchedulingHint(effectiveQoS, effectiveRelPri);
    }
    return ov;
}

int pthread_override_qos_class_end_np(pthread_override_t override)
{
    if (override == NULL) {
        return EINVAL;
    }
    pthread_t target;
    bool found = false;
    qos_class_t effectiveQoS = QOS_CLASS_DEFAULT;
    int effectiveRelPri = 0;

    pthread_mutex_lock(&gATQoSMutex);
    struct pthread_override_s **cur = &gATOverridesList;
    while (*cur != NULL) {
        if (*cur == override) {
            target = override->target;
            *cur = override->next;
            found = true;
            break;
        }
        cur = &(*cur)->next;
    }
    if (found) {
        ATThreadQoSEntry *entry = gATThreadQoSList;
        while (entry != NULL) {
            if (pthread_equal(entry->thread, target)) {
                ATRecomputeEffectiveQoSLocked(entry);
                effectiveQoS = entry->effectiveQoS;
                effectiveRelPri = entry->effectiveRelPri;
                break;
            }
            entry = entry->next;
        }
    }
    pthread_mutex_unlock(&gATQoSMutex);

    if (!found) {
        return EINVAL;
    }
    if (pthread_equal(target, pthread_self())) {
        ATApplySchedulingHint(effectiveQoS, effectiveRelPri);
    }
    free(override);
    return 0;
}

int posix_spawnattr_set_qos_class_np(posix_spawnattr_t * restrict attr,
                                     qos_class_t qos_class)
{
    if (attr == NULL || (qos_class != QOS_CLASS_UTILITY && qos_class != QOS_CLASS_BACKGROUND)) {
        return EINVAL;
    }
    return ATSetAttrQoS(&gATSpawnAttrQoSList, attr, qos_class, 0);
}

int posix_spawnattr_get_qos_class_np(const posix_spawnattr_t * restrict attr,
                                     qos_class_t * restrict qos_class)
{
    return ATGetAttrQoS(gATSpawnAttrQoSList, attr, qos_class, NULL);
}
