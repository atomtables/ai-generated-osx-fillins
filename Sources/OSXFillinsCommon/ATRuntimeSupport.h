#ifndef AT_RUNTIME_SUPPORT_H
#define AT_RUNTIME_SUPPORT_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

/* Portable OS version string parser (e.g., "10.9.5", "10.10", "10.10.3").
 * Returns true on valid numeric input; missing minor/patch default to 0. */
bool ATParseOSVersionString(const char *versionString,
                            long *outMajor,
                            long *outMinor,
                            long *outPatch);

/* Compares current version against target version.
 * Returns true iff current >= target. */
bool ATIsOSVersionAtLeast(long curMajor, long curMinor, long curPatch,
                          long reqMajor, long reqMinor, long reqPatch);

/* Reads OSXFILLINS_SPOOF_OS environment variable if set to a valid version string. */
bool ATGetSpoofedOSVersion(long *outMajor, long *outMinor, long *outPatch);

#if defined(__APPLE__) && defined(__OBJC__)
#import <objc/runtime.h>

/* Adds an instance method to cls only if cls itself does not already implement it.
 * Note: checks class_copyMethodList on cls (or optionally inherits via respondsToSelector). */
BOOL ATAddInstanceMethodIfMissing(Class cls, SEL selector, IMP imp, const char *types);

/* Adds a class method to cls only if the metaclass does not already implement it. */
BOOL ATAddClassMethodIfMissing(Class cls, SEL selector, IMP imp, const char *types);

/* Safely exchanges two instance method implementations on cls. */
BOOL ATSwizzleInstanceMethod(Class cls, SEL originalSelector, SEL swizzledSelector);

/* Safely exchanges two class method implementations on cls. */
BOOL ATSwizzleClassMethod(Class cls, SEL originalSelector, SEL swizzledSelector);

/* Returns YES if the running OS version is strictly lower than 10.10.0. */
BOOL ATIsRunningPreYosemite(void);
#endif

#if defined(__cplusplus)
}
#endif

#endif /* AT_RUNTIME_SUPPORT_H */
