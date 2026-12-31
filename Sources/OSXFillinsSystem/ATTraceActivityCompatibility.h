#ifndef AT_TRACE_ACTIVITY_COMPATIBILITY_H
#define AT_TRACE_ACTIVITY_COMPATIBILITY_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

typedef uint64_t os_activity_t;
typedef uint32_t os_breadcrumb_t;
typedef uint32_t os_activity_flag_t;

#define OS_ACTIVITY_NULL          ((os_activity_t)0)
#define OS_ACTIVITY_FLAG_DEFAULT  ((os_activity_flag_t)0)
#define OS_ACTIVITY_FLAG_DETACHED ((os_activity_flag_t)1)

#define OS_TRACE_TYPE_RELEASE ((uint8_t)0x00)
#define OS_TRACE_TYPE_DEBUG   ((uint8_t)0x02)
#define OS_TRACE_TYPE_ERROR   ((uint8_t)0x10)
#define OS_TRACE_TYPE_FAULT   ((uint8_t)0x11)

os_activity_t _os_activity_start(void *dso, const char *description, os_activity_flag_t flags);
void os_activity_end(os_activity_t activity_id);
unsigned int os_activity_get_active(os_activity_t *entries, unsigned int *count);
void _os_activity_initiate_f(void *dso,
                             const char *description,
                             os_activity_flag_t flags,
                             void *context,
                             void (*activity_func)(void *context));
void _os_activity_set_breadcrumb(void *dso, const char *name);
bool os_trace_debug_enabled(void);

/* OS X 10.11+ Libc helper referenced by modern compilers/apps (e.g. Chrome) */
void abort_report_np(const char *fmt, ...) __attribute__((noreturn, format(printf, 1, 2)));

#if defined(__BLOCKS__)
void _os_activity_initiate(void *dso,
                           const char *description,
                           os_activity_flag_t flags,
                           void (^activity_block)(void));
void _os_trace_with_buffer(void *dso,
                           const char *message,
                           uint8_t type,
                           const void *buffer,
                           size_t buffer_size,
                           void (^payload)(void *xdict));
#endif

#if defined(__cplusplus)
}
#endif

#endif /* AT_TRACE_ACTIVITY_COMPATIBILITY_H */
