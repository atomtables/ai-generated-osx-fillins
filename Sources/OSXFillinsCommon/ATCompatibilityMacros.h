#ifndef AT_COMPATIBILITY_MACROS_H
#define AT_COMPATIBILITY_MACROS_H

#include <TargetConditionals.h>

#if defined(__has_include)
#if __has_include(<AvailabilityMacros.h>)
#include <AvailabilityMacros.h>
#endif
#endif

#if !defined(AT_EXPORT)
#if defined(__cplusplus)
#define AT_EXPORT extern "C" __attribute__((visibility("default")))
#else
#define AT_EXPORT extern __attribute__((visibility("default")))
#endif
#endif

#if !defined(AT_VISIBLE)
#define AT_VISIBLE __attribute__((visibility("default")))
#endif

#if !defined(AT_PRIVATE)
#define AT_PRIVATE __attribute__((visibility("hidden")))
#endif

#if !defined(AT_WEAK)
#define AT_WEAK __attribute__((weak))
#endif

/* True when compiling with an SDK older than OS X 10.10 (such as Xcode 5 / 10.9 SDK). */
#if !defined(AT_SDK_HAS_10_10)
#if defined(__MAC_10_10) && defined(__MAC_OS_X_VERSION_MAX_ALLOWED) && (__MAC_OS_X_VERSION_MAX_ALLOWED >= 101000)
#define AT_SDK_HAS_10_10 1
#else
#define AT_SDK_HAS_10_10 0
#endif
#endif

#if !defined(AT_SDK_HAS_10_10_3)
#if defined(__MAC_10_10_3) && defined(__MAC_OS_X_VERSION_MAX_ALLOWED) && (__MAC_OS_X_VERSION_MAX_ALLOWED >= 101003)
#define AT_SDK_HAS_10_10_3 1
#else
#define AT_SDK_HAS_10_10_3 0
#endif
#endif

#if !defined(NS_DESIGNATED_INITIALIZER)
#if defined(__has_attribute) && __has_attribute(objc_designated_initializer)
#define NS_DESIGNATED_INITIALIZER __attribute__((objc_designated_initializer))
#else
#define NS_DESIGNATED_INITIALIZER
#endif
#endif

#if !defined(NS_ASSUME_NONNULL_BEGIN)
#define NS_ASSUME_NONNULL_BEGIN
#define NS_ASSUME_NONNULL_END
#endif

#if !defined(NS_EXTENSION_UNAVAILABLE_MAC)
#define NS_EXTENSION_UNAVAILABLE_MAC(_msg)
#endif

#if !defined(AT_UNUSED)
#define AT_UNUSED __attribute__((unused))
#endif

#if !defined(AT_CONSTRUCTOR)
#define AT_CONSTRUCTOR __attribute__((constructor))
#endif

#endif /* AT_COMPATIBILITY_MACROS_H */
