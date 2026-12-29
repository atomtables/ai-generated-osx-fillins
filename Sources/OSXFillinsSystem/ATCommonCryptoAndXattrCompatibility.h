#ifndef AT_COMMON_CRYPTO_AND_XATTR_COMPATIBILITY_H
#define AT_COMMON_CRYPTO_AND_XATTR_COMPATIBILITY_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

#if !defined(kCCSuccess)
#define kCCSuccess 0
#endif
#if !defined(kCCParamError)
#define kCCParamError (-4300)
#endif
#if !defined(kCCOverflow)
#define kCCOverflow (-4306)
#endif
#if !defined(kCCRNGFailure)
#define kCCRNGFailure (-4307)
#endif

typedef int32_t CCRNGStatus;

/* OS X 10.10 <CommonCrypto/CommonRandom.h> */
CCRNGStatus CCRandomGenerateBytes(void *bytes, size_t count);

/* OS X 10.10 <xattr_flags.h> */
#if !defined(XATTR_OPERATION_INTENT_COPY)
#define XATTR_OPERATION_INTENT_COPY  1
#define XATTR_OPERATION_INTENT_SAVE  2
#define XATTR_OPERATION_INTENT_SHARE 3
#define XATTR_OPERATION_INTENT_SYNC  4
#endif

#if !defined(XATTR_FLAG_NO_EXPORT)
#define XATTR_FLAG_NO_EXPORT         ((xattr_flags_t)0x0001)
#define XATTR_FLAG_CONTENT_DEPENDENT ((xattr_flags_t)0x0002)
#define XATTR_FLAG_NEVER_PRESERVE    ((xattr_flags_t)0x0004)
#define XATTR_FLAG_SYNCABLE          ((xattr_flags_t)0x0008)
#endif

typedef unsigned int xattr_operation_intent_t;
typedef uint64_t xattr_flags_t;

int xattr_preserve_for_intent(const char *name, xattr_operation_intent_t intent);
char *xattr_name_with_flags(const char *name, xattr_flags_t flags);
char *xattr_name_without_flags(const char *name);
xattr_flags_t xattr_flags_from_name(const char *name);
int xattr_intent_with_flags(xattr_operation_intent_t intent, xattr_flags_t flags);

#if defined(__APPLE__)
/* OS X 10.10 <notify.h> */
bool notify_is_valid_token(int val);

/* OS X 10.10 exported <libkern/OSAtomic.h> functions */
int32_t OSAtomicIncrement32(volatile int32_t *theValue);
int32_t OSAtomicIncrement32Barrier(volatile int32_t *theValue);
int32_t OSAtomicDecrement32(volatile int32_t *theValue);
int32_t OSAtomicDecrement32Barrier(volatile int32_t *theValue);
int64_t OSAtomicIncrement64(volatile int64_t *theValue);
int64_t OSAtomicIncrement64Barrier(volatile int64_t *theValue);
int64_t OSAtomicDecrement64(volatile int64_t *theValue);
int64_t OSAtomicDecrement64Barrier(volatile int64_t *theValue);
#endif

#if defined(__cplusplus)
}
#endif

#endif /* AT_COMMON_CRYPTO_AND_XATTR_COMPATIBILITY_H */
