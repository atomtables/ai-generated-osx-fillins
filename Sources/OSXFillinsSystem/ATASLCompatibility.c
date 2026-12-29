#include "ATASLCompatibility.h"

#if defined(__APPLE__)
#include <pthread.h>
#include <stdarg.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if !defined(ASL_TYPE_UNDEF)
#define ASL_TYPE_UNDEF 0xffffffffU
#endif

typedef struct ATASLRefEntry {
    asl_object_t obj;
    int32_t refcount;
    struct ATASLRefEntry *next;
} ATASLRefEntry;

static pthread_mutex_t gATASLMutex = PTHREAD_MUTEX_INITIALIZER;
static ATASLRefEntry *gATASLRefs = NULL;

asl_object_t asl_open_path(const char *path, uint32_t opts)
{
    aslclient client = asl_open(NULL, NULL, opts);
    if (client != NULL && path != NULL) {
        (void)asl_add_log_file(client, -1);
    }
    return (asl_object_t)client;
}

int asl_fetch_key_val_op(asl_object_t msg, uint32_t n,
                         const char **key, const char **val, uint32_t *op)
{
    if (msg == NULL) {
        return -1;
    }
    const char *k = asl_key(msg, n);
    if (k == NULL) {
        return -1;
    }
    if (key != NULL) {
        *key = k;
    }
    if (val != NULL) {
        *val = asl_get(msg, k);
    }
    if (op != NULL) {
        *op = 0;
    }
    return 0;
}

int asl_log_message(int level, const char *format, ...)
{
    if (format == NULL) {
        return -1;
    }
    va_list ap;
    va_start(ap, format);
    int result = asl_vlog(NULL, NULL, level, format, ap);
    va_end(ap);
    return result;
}

asl_object_t asl_retain(asl_object_t obj)
{
    if (obj == NULL) {
        return NULL;
    }
    pthread_mutex_lock(&gATASLMutex);
    ATASLRefEntry *entry = gATASLRefs;
    while (entry != NULL) {
        if (entry->obj == obj) {
            entry->refcount++;
            pthread_mutex_unlock(&gATASLMutex);
            return obj;
        }
        entry = entry->next;
    }
    entry = (ATASLRefEntry *)malloc(sizeof(*entry));
    if (entry != NULL) {
        entry->obj = obj;
        entry->refcount = 2; /* caller's initial ref + retained ref */
        entry->next = gATASLRefs;
        gATASLRefs = entry;
    }
    pthread_mutex_unlock(&gATASLMutex);
    return obj;
}

void asl_release(asl_object_t obj)
{
    if (obj == NULL) {
        return;
    }
    bool shouldFree = true;
    pthread_mutex_lock(&gATASLMutex);
    ATASLRefEntry **cur = &gATASLRefs;
    while (*cur != NULL) {
        if ((*cur)->obj == obj) {
            (*cur)->refcount--;
            if ((*cur)->refcount <= 0) {
                ATASLRefEntry *done = *cur;
                *cur = done->next;
                free(done);
                shouldFree = true;
            } else {
                shouldFree = false;
            }
            break;
        }
        cur = &(*cur)->next;
    }
    pthread_mutex_unlock(&gATASLMutex);

    if (shouldFree) {
        asl_free(obj);
    }
}

uint32_t asl_get_type(asl_object_t obj)
{
    return obj != NULL ? ASL_TYPE_MSG : ASL_TYPE_UNDEF;
}

void asl_append(asl_object_t obj, asl_object_t obj_to_add)
{
    (void)obj;
    (void)obj_to_add;
}

void asl_prepend(asl_object_t obj, asl_object_t obj_to_add)
{
    (void)obj;
    (void)obj_to_add;
}

size_t asl_count(asl_object_t obj)
{
    return obj != NULL ? 1 : 0;
}

asl_object_t asl_get_index(asl_object_t list, size_t index)
{
    return (list != NULL && index == 0) ? list : NULL;
}

char *asl_format(asl_object_t msg, const char *msg_fmt, const char *time_fmt,
                 uint32_t text_encoding)
{
    (void)msg_fmt;
    (void)time_fmt;
    (void)text_encoding;
    if (msg == NULL) {
        return NULL;
    }
    const char *text = asl_get(msg, ASL_KEY_MSG);
    if (text == NULL) {
        text = "";
    }
    return strdup(text);
}

asl_object_t asl_next(asl_object_t obj)
{
    (void)obj;
    return NULL;
}

asl_object_t asl_prev(asl_object_t obj)
{
    (void)obj;
    return NULL;
}

void asl_reset_iteration(asl_object_t obj, size_t position)
{
    (void)obj;
    (void)position;
}

asl_object_t asl_match(asl_object_t data, asl_object_t querylist,
                       size_t *last, size_t start, size_t count,
                       uint32_t duration, int32_t direction)
{
    (void)data;
    (void)querylist;
    (void)start;
    (void)count;
    (void)duration;
    (void)direction;
    if (last != NULL) {
        *last = 0;
    }
    return NULL;
}

#endif /* __APPLE__ */
