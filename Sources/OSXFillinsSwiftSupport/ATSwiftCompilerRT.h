#ifndef AT_SWIFT_COMPILER_RT_H
#define AT_SWIFT_COMPILER_RT_H

#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

/* Compiler-rt OS availability check helpers emitted for @available / #available. */
int32_t __isOSVersionAtLeast(int32_t major, int32_t minor, int32_t subminor);
int32_t __isPlatformVersionAtLeast(uint32_t platform,
                                   uint32_t major,
                                   uint32_t minor,
                                   uint32_t subminor);

/* Reads effective OS version (honoring OSXFILLINS_SPOOF_OS when set). */
int ATGetEffectiveOSVersion(long *outMajor, long *outMinor, long *outPatch);

#if defined(__cplusplus)
}
#endif

#endif /* AT_SWIFT_COMPILER_RT_H */
