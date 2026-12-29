#import "ATNSProcessInfoCompatibility.h"

#import "ATRuntimeSupport.h"
#import <sys/sysctl.h>

NSString * const NSProcessInfoThermalStateDidChangeNotification =
    @"NSProcessInfoThermalStateDidChangeNotification";

static BOOL ATReadOperatingSystemVersion(NSOperatingSystemVersion *outVersion)
{
    if (outVersion == NULL) {
        return NO;
    }

    long major = 0;
    long minor = 0;
    long patch = 0;

    if (ATGetSpoofedOSVersion(&major, &minor, &patch)) {
        outVersion->majorVersion = major;
        outVersion->minorVersion = minor;
        outVersion->patchVersion = patch;
        return YES;
    }

    NSDictionary *plist = [NSDictionary dictionaryWithContentsOfFile:
                           @"/System/Library/CoreServices/SystemVersion.plist"];
    NSString *versionString = [plist objectForKey:@"ProductVersion"];
    if (versionString != nil &&
        ATParseOSVersionString([versionString UTF8String], &major, &minor, &patch)) {
        outVersion->majorVersion = major;
        outVersion->minorVersion = minor;
        outVersion->patchVersion = patch;
        return YES;
    }

    /* Sandbox fallback: map Darwin kern.osrelease (e.g. 13.4.0 -> 10.9.4). */
    char release[64] = { 0 };
    size_t releaseSize = sizeof(release);
    if (sysctlbyname("kern.osrelease", release, &releaseSize, NULL, 0) == 0) {
        long darwinMajor = 0;
        long darwinMinor = 0;
        long darwinPatch = 0;
        if (ATParseOSVersionString(release, &darwinMajor, &darwinMinor, &darwinPatch) &&
            darwinMajor >= 5) {
            outVersion->majorVersion = 10;
            outVersion->minorVersion = darwinMajor - 4;
            outVersion->patchVersion = darwinMinor;
            return YES;
        }
    }

    outVersion->majorVersion = 0;
    outVersion->minorVersion = 0;
    outVersion->patchVersion = 0;
    return NO;
}

@implementation NSProcessInfo (ATOSXFillins)

- (NSOperatingSystemVersion)operatingSystemVersion
{
    NSOperatingSystemVersion version = { 0, 0, 0 };
    ATReadOperatingSystemVersion(&version);
    return version;
}

- (BOOL)isOperatingSystemAtLeastVersion:(NSOperatingSystemVersion)version
{
    NSOperatingSystemVersion current = { 0, 0, 0 };
    if (!ATReadOperatingSystemVersion(&current)) {
        return NO;
    }
    return ATIsOSVersionAtLeast(current.majorVersion,
                                current.minorVersion,
                                current.patchVersion,
                                version.majorVersion,
                                version.minorVersion,
                                version.patchVersion);
}

- (NSProcessInfoThermalState)thermalState
{
    return NSProcessInfoThermalStateNominal;
}

@end
