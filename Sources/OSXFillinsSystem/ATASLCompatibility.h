#ifndef AT_ASL_COMPATIBILITY_H
#define AT_ASL_COMPATIBILITY_H

#if defined(__APPLE__)
#include <asl.h>
#include <stddef.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

typedef aslmsg asl_object_t;

asl_object_t asl_open_path(const char *path, uint32_t opts);
int asl_fetch_key_val_op(asl_object_t msg, uint32_t n,
                         const char **key, const char **val, uint32_t *op);
int asl_log_message(int level, const char *format, ...);
asl_object_t asl_retain(asl_object_t obj);
void asl_release(asl_object_t obj);
uint32_t asl_get_type(asl_object_t obj);
void asl_append(asl_object_t obj, asl_object_t obj_to_add);
void asl_prepend(asl_object_t obj, asl_object_t obj_to_add);
size_t asl_count(asl_object_t obj);
asl_object_t asl_get_index(asl_object_t list, size_t index);
char *asl_format(asl_object_t msg, const char *msg_fmt, const char *time_fmt,
                 uint32_t text_encoding);
asl_object_t asl_next(asl_object_t obj);
asl_object_t asl_prev(asl_object_t obj);
void asl_reset_iteration(asl_object_t obj, size_t position);
asl_object_t asl_match(asl_object_t data, asl_object_t querylist,
                       size_t *last, size_t start, size_t count,
                       uint32_t duration, int32_t direction);

#if defined(__cplusplus)
}
#endif

#endif /* __APPLE__ */
#endif /* AT_ASL_COMPATIBILITY_H */
