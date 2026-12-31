#include "ATTraceActivityCompatibility.h"

#include <pthread.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>

#define AT_MAX_ACTIVITY_DEPTH 64

typedef struct ATActivityStack {
    os_activity_t ids[AT_MAX_ACTIVITY_DEPTH];
    unsigned int depth;
} ATActivityStack;

static pthread_once_t gATActivityKeyOnce = PTHREAD_ONCE_INIT;
static pthread_key_t gATActivityKey;
static volatile uint64_t gATNextActivityID = 1;

static void ATActivityStackFree(void *ptr)
{
    free(ptr);
}

static void ATActivityInitKey(void)
{
    (void)pthread_key_create(&gATActivityKey, ATActivityStackFree);
}

static ATActivityStack *ATGetActivityStack(bool createIfMissing)
{
    pthread_once(&gATActivityKeyOnce, ATActivityInitKey);
    ATActivityStack *stack = (ATActivityStack *)pthread_getspecific(gATActivityKey);
    if (stack == NULL && createIfMissing) {
        stack = (ATActivityStack *)calloc(1, sizeof(*stack));
        if (stack != NULL) {
            (void)pthread_setspecific(gATActivityKey, stack);
        }
    }
    return stack;
}

os_activity_t _os_activity_start(void *dso, const char *description, os_activity_flag_t flags)
{
    (void)dso;
    (void)description;
    (void)flags;

    os_activity_t activityID = (os_activity_t)__sync_fetch_and_add(&gATNextActivityID, 1);
    ATActivityStack *stack = ATGetActivityStack(true);
    if (stack != NULL && stack->depth < AT_MAX_ACTIVITY_DEPTH) {
        stack->ids[stack->depth++] = activityID;
    }
    return activityID;
}

void os_activity_end(os_activity_t activity_id)
{
    if (activity_id == OS_ACTIVITY_NULL) {
        return;
    }
    ATActivityStack *stack = ATGetActivityStack(false);
    if (stack == NULL || stack->depth == 0) {
        return;
    }
    for (unsigned int i = stack->depth; i > 0; i--) {
        if (stack->ids[i - 1] == activity_id) {
            stack->depth = i - 1;
            return;
        }
    }
}

unsigned int os_activity_get_active(os_activity_t *entries, unsigned int *count)
{
    ATActivityStack *stack = ATGetActivityStack(false);
    unsigned int depth = (stack != NULL) ? stack->depth : 0;
    unsigned int maxWrite = (count != NULL) ? *count : 0;
    unsigned int toWrite = (depth < maxWrite) ? depth : maxWrite;

    if (entries != NULL) {
        for (unsigned int i = 0; i < toWrite; i++) {
            entries[i] = stack->ids[depth - 1 - i];
        }
    }
    if (count != NULL) {
        *count = toWrite;
    }
    return depth;
}

void _os_activity_initiate_f(void *dso,
                             const char *description,
                             os_activity_flag_t flags,
                             void *context,
                             void (*activity_func)(void *context))
{
    if (activity_func == NULL) {
        return;
    }
    os_activity_t activityID = _os_activity_start(dso, description, flags);
    activity_func(context);
    os_activity_end(activityID);
}

void _os_activity_set_breadcrumb(void *dso, const char *name)
{
    (void)dso;
    (void)name;
}

bool os_trace_debug_enabled(void)
{
    return false;
}

void abort_report_np(const char *fmt, ...)
{
    char buf[1024];
    if (fmt != NULL) {
        va_list ap;
        va_start(ap, fmt);
        vsnprintf(buf, sizeof(buf), fmt, ap);
        va_end(ap);
        fprintf(stderr, "abort_report_np: %s\n", buf);
        fflush(stderr);
    }
    abort();
}

#if defined(__BLOCKS__)
void _os_activity_initiate(void *dso,
                           const char *description,
                           os_activity_flag_t flags,
                           void (^activity_block)(void))
{
    if (activity_block == NULL) {
        return;
    }
    os_activity_t activityID = _os_activity_start(dso, description, flags);
    activity_block();
    os_activity_end(activityID);
}

void _os_trace_with_buffer(void *dso,
                           const char *message,
                           uint8_t type,
                           const void *buffer,
                           size_t buffer_size,
                           void (^payload)(void *xdict))
{
    (void)dso;
    (void)buffer;
    (void)buffer_size;
    (void)payload;
    if (type == OS_TRACE_TYPE_FAULT && message != NULL) {
        fprintf(stderr, "OSXFillins [os_trace fault]: %s\n", message);
    }
}
#endif
