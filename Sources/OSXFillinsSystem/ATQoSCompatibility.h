#ifndef AT_QOS_COMPATIBILITY_H
#define AT_QOS_COMPATIBILITY_H

#include <pthread.h>
#include <spawn.h>
#include <stdbool.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

#if !defined(QOS_MIN_RELATIVE_PRIORITY)
#define QOS_MIN_RELATIVE_PRIORITY (-15)
#endif

#if !defined(AT_QOS_CLASS_DEFINED)
#define AT_QOS_CLASS_DEFINED 1
typedef enum : unsigned int {
    QOS_CLASS_USER_INTERACTIVE = 0x21,
    QOS_CLASS_USER_INITIATED   = 0x19,
    QOS_CLASS_DEFAULT          = 0x15,
    QOS_CLASS_UTILITY          = 0x11,
    QOS_CLASS_BACKGROUND       = 0x09,
    QOS_CLASS_UNSPECIFIED      = 0x00,
} qos_class_t;
#endif

typedef struct pthread_override_s *pthread_override_t;

/* Portable validation & mapping helpers (also used by native unit tests). */
bool ATQoSIsValidClass(qos_class_t qosClass);
bool ATQoSIsValidRelativePriority(int relativePriority);
int ATQoSClassRank(qos_class_t qosClass);
long ATDispatchMapQoSToGlobalPriority(qos_class_t qosClass);
qos_class_t ATDispatchMapGlobalPriorityToQoS(long priority);

/* OS X 10.10 <sys/qos.h> */
qos_class_t qos_class_self(void);
qos_class_t qos_class_main(void);

/* OS X 10.10 <pthread/qos.h> */
int pthread_attr_set_qos_class_np(pthread_attr_t *attr,
                                  qos_class_t qos_class,
                                  int relative_priority);
int pthread_attr_get_qos_class_np(pthread_attr_t * restrict attr,
                                  qos_class_t * restrict qos_class,
                                  int * restrict relative_priority);
int pthread_set_qos_class_self_np(qos_class_t qos_class,
                                  int relative_priority);
int pthread_get_qos_class_np(pthread_t thread,
                             qos_class_t * restrict qos_class,
                             int * restrict relative_priority);
int pthread_set_qos_class_np(pthread_t thread,
                             qos_class_t qos_class,
                             int relative_priority);
pthread_override_t pthread_override_qos_class_start_np(pthread_t thread,
                                                       qos_class_t qos_class,
                                                       int relative_priority);
int pthread_override_qos_class_end_np(pthread_override_t override);

/* OS X 10.10 <pthread/spawn.h> */
int posix_spawnattr_set_qos_class_np(posix_spawnattr_t * restrict attr,
                                     qos_class_t qos_class);
int posix_spawnattr_get_qos_class_np(const posix_spawnattr_t * restrict attr,
                                     qos_class_t * restrict qos_class);

#if defined(__cplusplus)
}
#endif

#endif /* AT_QOS_COMPATIBILITY_H */
