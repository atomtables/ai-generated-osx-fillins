#import "ATNSProcessInfoCompatibility.h"

#import <Carbon/Carbon.h>

NSString * const NSProcessInfoThermalStateDidChangeNotification = @"NSProcessInfoThermalStateDidChangeNotification";

static BOOL ATGetOperatingSystemVersion(NSOperatingSystemVersion *version)
{
    SInt32 majorVersion = 0;
    SInt32 minorVersion = 0;
    SInt32 patchVersion = 0;
    OSErr status = Gestalt(gestaltSystemVersionMajor, &majorVersion);

    if (status == noErr) {
        status = Gestalt(gestaltSystemVersionMinor, &minorVersion);
    }
    if (status == noErr) {
        status = Gestalt(gestaltSystemVersionBugFix, &patchVersion);
    }
    if (status != noErr) {
        NSLog(@"OSXFillins: Gestalt could not read the operating system version (%d).", status);
        return NO;
    }

    version->majorVersion = majorVersion;
    version->minorVersion = minorVersion;
    version->patchVersion = patchVersion;
    return YES;
}

@implementation NSProcessInfo (ATOSXFillins)

- (NSOperatingSystemVersion)operatingSystemVersion
{
    NSOperatingSystemVersion version = { 0, 0, 0 };
    ATGetOperatingSystemVersion(&version);
    return version;
}

- (BOOL)isOperatingSystemAtLeastVersion:(NSOperatingSystemVersion)version
{
    NSOperatingSystemVersion currentVersion = { 0, 0, 0 };
    if (!ATGetOperatingSystemVersion(&currentVersion)) {
        return NO;
    }

    if (currentVersion.majorVersion != version.majorVersion) {
        return currentVersion.majorVersion > version.majorVersion;
    }
    if (currentVersion.minorVersion != version.minorVersion) {
        return currentVersion.minorVersion > version.minorVersion;
    }
    return currentVersion.patchVersion >= version.patchVersion;
}

- (NSProcessInfoThermalState)thermalState
{
    return NSProcessInfoThermalStateNominal;
}

@end
