#ifndef AT_DISPATCH_BLOCK_COMPATIBILITY_H
#define AT_DISPATCH_BLOCK_COMPATIBILITY_H

#include "ATQoSCompatibility.h"

#if defined(__APPLE__)
#include <dispatch/dispatch.h>

#if defined(__cplusplus)
extern "C" {
#endif

typedef qos_class_t dispatch_qos_class_t;

typedef enum : unsigned long {
    DISPATCH_BLOCK_BARRIER           = 0x1,
    DISPATCH_BLOCK_DETACHED          = 0x2,
    DISPATCH_BLOCK_ASSIGN_CURRENT    = 0x4,
    DISPATCH_BLOCK_NO_QOS_CLASS      = 0x8,
    DISPATCH_BLOCK_INHERIT_QOS_CLASS = 0x10,
    DISPATCH_BLOCK_ENFORCE_QOS_CLASS = 0x20,
} dispatch_block_flags_t;

dispatch_block_t dispatch_block_create(dispatch_block_flags_t flags,
                                       dispatch_block_t block);
dispatch_block_t dispatch_block_create_with_qos_class(dispatch_block_flags_t flags,
                                                      dispatch_qos_class_t qos_class,
                                                      int relative_priority,
                                                      dispatch_block_t block);
dispatch_block_t dispatch_block_create_with_voucher(dispatch_block_flags_t flags,
                                                    void *voucher,
                                                    dispatch_block_t block);
dispatch_block_t dispatch_block_create_with_voucher_and_qos_class(dispatch_block_flags_t flags,
                                                                  void *voucher,
                                                                  dispatch_qos_class_t qos_class,
                                                                  int relative_priority,
                                                                  dispatch_block_t block);
void dispatch_block_perform(dispatch_block_flags_t flags,
                            dispatch_block_t block);
long dispatch_block_wait(dispatch_block_t block,
                         dispatch_time_t timeout);
void dispatch_block_notify(dispatch_block_t block,
                           dispatch_queue_t queue,
                           dispatch_block_t notification_block);
void dispatch_block_cancel(dispatch_block_t block);
long dispatch_block_testcancel(dispatch_block_t block);

dispatch_queue_attr_t dispatch_queue_attr_make_with_qos_class(dispatch_queue_attr_t attr,
                                                              dispatch_qos_class_t qos_class,
                                                              int relative_priority);
dispatch_qos_class_t dispatch_queue_get_qos_class(dispatch_queue_t queue,
                                                  int *relative_priority_ptr);

void *os_retain(void *object);
void os_release(void *object);

#if defined(__cplusplus)
}
#endif

#endif /* __APPLE__ */
#endif /* AT_DISPATCH_BLOCK_COMPATIBILITY_H */
