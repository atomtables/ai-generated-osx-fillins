#include "ATDispatchBlockCompatibility.h"

#if defined(__APPLE__)
#include <Block.h>
#include <objc/runtime.h>
#include <pthread.h>
#include <stdlib.h>

#define AT_DISPATCH_BLOCK_VALID_FLAGS 0x3fUL

typedef struct ATDispatchBlockState {
    const void *wrapperKey;
    dispatch_block_t originalBlock;
    dispatch_group_t group;
    dispatch_block_flags_t flags;
    qos_class_t qosClass;
    int relativePriority;
    volatile int32_t cancelled;
    volatile int32_t executed;
    struct ATDispatchBlockState *next;
} ATDispatchBlockState;

static pthread_mutex_t gATBlockTableMutex = PTHREAD_MUTEX_INITIALIZER;
static ATDispatchBlockState *gATBlockStateList = NULL;

static ATDispatchBlockState *ATLookupBlockState(dispatch_block_t block)
{
    if (block == NULL) {
        return NULL;
    }
    pthread_mutex_lock(&gATBlockTableMutex);
    ATDispatchBlockState *state = gATBlockStateList;
    while (state != NULL) {
        if (state->wrapperKey == (const void *)block) {
            pthread_mutex_unlock(&gATBlockTableMutex);
            return state;
        }
        state = state->next;
    }
    pthread_mutex_unlock(&gATBlockTableMutex);
    return NULL;
}

static void ATRegisterBlockState(const void *wrapperKey, ATDispatchBlockState *state)
{
    state->wrapperKey = wrapperKey;
    pthread_mutex_lock(&gATBlockTableMutex);
    state->next = gATBlockStateList;
    gATBlockStateList = state;
    pthread_mutex_unlock(&gATBlockTableMutex);
}

static void ATExecuteBlockState(ATDispatchBlockState *state)
{
    if (!__sync_bool_compare_and_swap(&state->executed, 0, 1)) {
        return;
    }

    if (state->cancelled == 0 && state->originalBlock != NULL) {
        qos_class_t prevQoS = QOS_CLASS_DEFAULT;
        int prevRelPri = 0;
        bool restoreQoS = false;
        if (ATQoSIsValidClass(state->qosClass) &&
            (state->flags & DISPATCH_BLOCK_ENFORCE_QOS_CLASS ||
             !(state->flags & DISPATCH_BLOCK_INHERIT_QOS_CLASS))) {
            (void)pthread_get_qos_class_np(pthread_self(), &prevQoS, &prevRelPri);
            (void)pthread_set_qos_class_self_np(state->qosClass, state->relativePriority);
            restoreQoS = true;
        }

        state->originalBlock();

        if (restoreQoS && ATQoSIsValidClass(prevQoS)) {
            (void)pthread_set_qos_class_self_np(prevQoS, prevRelPri);
        }
    }

    if (state->group != NULL) {
        dispatch_group_leave(state->group);
    }
}

dispatch_block_t dispatch_block_create(dispatch_block_flags_t flags,
                                       dispatch_block_t block)
{
    return dispatch_block_create_with_qos_class(flags,
                                                QOS_CLASS_UNSPECIFIED,
                                                0,
                                                block);
}

dispatch_block_t dispatch_block_create_with_qos_class(dispatch_block_flags_t flags,
                                                      dispatch_qos_class_t qos_class,
                                                      int relative_priority,
                                                      dispatch_block_t block)
{
    if (block == NULL || (flags & ~AT_DISPATCH_BLOCK_VALID_FLAGS) != 0) {
        return NULL;
    }
    if (qos_class != QOS_CLASS_UNSPECIFIED && !ATQoSIsValidClass(qos_class)) {
        return NULL;
    }
    if (!ATQoSIsValidRelativePriority(relative_priority)) {
        return NULL;
    }

    ATDispatchBlockState *state = (ATDispatchBlockState *)calloc(1, sizeof(*state));
    if (state == NULL) {
        return NULL;
    }

    state->originalBlock = Block_copy(block);
    state->group = dispatch_group_create();
    state->flags = flags;
    if (qos_class == QOS_CLASS_UNSPECIFIED && (flags & DISPATCH_BLOCK_ASSIGN_CURRENT)) {
        (void)pthread_get_qos_class_np(pthread_self(), &state->qosClass, &state->relativePriority);
    } else {
        state->qosClass = qos_class;
        state->relativePriority = relative_priority;
    }

    if (state->group != NULL) {
        dispatch_group_enter(state->group);
    }

    dispatch_block_t wrapper = ^{
        ATExecuteBlockState(state);
    };
    dispatch_block_t copiedWrapper = Block_copy(wrapper);
    ATRegisterBlockState((const void *)copiedWrapper, state);
    return copiedWrapper;
}

dispatch_block_t dispatch_block_create_with_voucher(dispatch_block_flags_t flags,
                                                    void *voucher,
                                                    dispatch_block_t block)
{
    (void)voucher;
    return dispatch_block_create(flags, block);
}

dispatch_block_t dispatch_block_create_with_voucher_and_qos_class(dispatch_block_flags_t flags,
                                                                  void *voucher,
                                                                  dispatch_qos_class_t qos_class,
                                                                  int relative_priority,
                                                                  dispatch_block_t block)
{
    (void)voucher;
    return dispatch_block_create_with_qos_class(flags, qos_class, relative_priority, block);
}

void dispatch_block_perform(dispatch_block_flags_t flags,
                            dispatch_block_t block)
{
    if (block == NULL || (flags & ~AT_DISPATCH_BLOCK_VALID_FLAGS) != 0) {
        return;
    }
    ATDispatchBlockState *state = ATLookupBlockState(block);
    if (state != NULL) {
        ATExecuteBlockState(state);
        return;
    }
    block();
}

long dispatch_block_wait(dispatch_block_t block, dispatch_time_t timeout)
{
    ATDispatchBlockState *state = ATLookupBlockState(block);
    if (state == NULL || state->group == NULL) {
        return 0;
    }
    return dispatch_group_wait(state->group, timeout);
}

void dispatch_block_notify(dispatch_block_t block,
                           dispatch_queue_t queue,
                           dispatch_block_t notification_block)
{
    if (queue == NULL || notification_block == NULL) {
        return;
    }
    ATDispatchBlockState *state = ATLookupBlockState(block);
    if (state == NULL || state->group == NULL) {
        dispatch_async(queue, notification_block);
        return;
    }
    dispatch_group_notify(state->group, queue, notification_block);
}

void dispatch_block_cancel(dispatch_block_t block)
{
    ATDispatchBlockState *state = ATLookupBlockState(block);
    if (state == NULL) {
        return;
    }
    __sync_lock_test_and_set(&state->cancelled, 1);
}

long dispatch_block_testcancel(dispatch_block_t block)
{
    ATDispatchBlockState *state = ATLookupBlockState(block);
    if (state == NULL) {
        return 0;
    }
    return state->cancelled != 0 ? 1L : 0L;
}

typedef struct ATQueueAttrBox {
    bool isConcurrent;
    qos_class_t qosClass;
    int relativePriority;
} ATQueueAttrBox;

/* Note: On OS X 10.9, callers pass the returned attr into dispatch_queue_create.
 * Since real 10.9 libdispatch only understands DISPATCH_QUEUE_SERIAL (NULL) and
 * DISPATCH_QUEUE_CONCURRENT, we return the underlying 10.9 attr directly when
 * not using a custom interposer so dispatch_queue_create will never crash! */
dispatch_queue_attr_t dispatch_queue_attr_make_with_qos_class(dispatch_queue_attr_t attr,
                                                              dispatch_qos_class_t qos_class,
                                                              int relative_priority)
{
    (void)qos_class;
    (void)relative_priority;
    return attr;
}

dispatch_qos_class_t dispatch_queue_get_qos_class(dispatch_queue_t queue,
                                                  int *relative_priority_ptr)
{
    if (relative_priority_ptr != NULL) {
        *relative_priority_ptr = 0;
    }
    if (queue == NULL) {
        return QOS_CLASS_UNSPECIFIED;
    }
    if (queue == dispatch_get_main_queue()) {
        return qos_class_main();
    }
    if (queue == dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0)) {
        return QOS_CLASS_USER_INITIATED;
    }
    if (queue == dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)) {
        return QOS_CLASS_DEFAULT;
    }
    if (queue == dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0)) {
        return QOS_CLASS_UTILITY;
    }
    if (queue == dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_BACKGROUND, 0)) {
        return QOS_CLASS_BACKGROUND;
    }
    return QOS_CLASS_UNSPECIFIED;
}

extern id objc_retain(id value);
extern void objc_release(id value);

void *os_retain(void *object)
{
    if (object == NULL) {
        return NULL;
    }
    return (void *)objc_retain((id)object);
}

void os_release(void *object)
{
    if (object == NULL) {
        return;
    }
    objc_release((id)object);
}

#endif /* __APPLE__ */
