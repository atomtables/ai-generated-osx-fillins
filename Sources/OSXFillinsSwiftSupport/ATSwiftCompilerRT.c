#include "ATSwiftCompilerRT.h"

#include "ATRuntimeSupport.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if defined(__APPLE__)
#include <sys/sysctl.h>
#endif

#define AT_PLATFORM_MACOS 1U

int ATGetEffectiveOSVersion(long *outMajor, long *outMinor, long *outPatch)
{
    long major = 0;
    long minor = 0;
    long patch = 0;

    if (ATGetSpoofedOSVersion(&major, &minor, &patch)) {
        if (outMajor != NULL) *outMajor = major;
        if (outMinor != NULL) *outMinor = minor;
        if (outPatch != NULL) *outPatch = patch;
        return 1;
    }

#if defined(__APPLE__)
    char release[64] = { 0 };
    size_t releaseSize = sizeof(release);
    if (sysctlbyname("kern.osrelease", release, &releaseSize, NULL, 0) == 0) {
        long dMajor = 0;
        long dMinor = 0;
        long dPatch = 0;
        if (ATParseOSVersionString(release, &dMajor, &dMinor, &dPatch) && dMajor >= 5) {
            if (outMajor != NULL) *outMajor = 10;
            if (outMinor != NULL) *outMinor = dMajor - 4;
            if (outPatch != NULL) *outPatch = dMinor;
            return 1;
        }
    }
#endif

    /* Conservative fallback when neither spoof env nor Darwin sysctl is available. */
    if (outMajor != NULL) *outMajor = 10;
    if (outMinor != NULL) *outMinor = 9;
    if (outPatch != NULL) *outPatch = 0;
    return 0;
}

int32_t __isOSVersionAtLeast(int32_t major, int32_t minor, int32_t subminor)
{
    long curMajor = 0;
    long curMinor = 0;
    long curPatch = 0;
    (void)ATGetEffectiveOSVersion(&curMajor, &curMinor, &curPatch);
    return ATIsOSVersionAtLeast(curMajor, curMinor, curPatch,
                                (long)major, (long)minor, (long)subminor) ? 1 : 0;
}

int32_t __isPlatformVersionAtLeast(uint32_t platform,
                                   uint32_t major,
                                   uint32_t minor,
                                   uint32_t subminor)
{
    if (platform != AT_PLATFORM_MACOS) {
        return 0;
    }
    return __isOSVersionAtLeast((int32_t)major, (int32_t)minor, (int32_t)subminor);
}
