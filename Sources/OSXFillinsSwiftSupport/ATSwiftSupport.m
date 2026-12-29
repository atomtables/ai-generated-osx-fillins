#import "ATSwiftSupport.h"

#import "ATRuntimeSupport.h"
#import "ATSwiftCompilerRT.h"

NSString * const ATOSXFillinsSwiftSupportVersion = @"1.0.0";

BOOL ATSwiftSupportIsSpoofingOSVersion(void)
{
    long major = 0, minor = 0, patch = 0;
    return ATGetSpoofedOSVersion(&major, &minor, &patch) ? YES : NO;
}

NSString *ATSwiftSupportEffectiveOSVersionString(void)
{
    long major = 0, minor = 0, patch = 0;
    ATGetEffectiveOSVersion(&major, &minor, &patch);
    return [NSString stringWithFormat:@"%ld.%ld.%ld", major, minor, patch];
}

@implementation ATSwiftSupport

+ (void)load
{
    /* Log once when explicit OS version spoofing is enabled for 10.10 Swift apps. */
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (ATSwiftSupportIsSpoofingOSVersion()) {
            NSLog(@"OSXFillinsSwiftSupport: OSXFILLINS_SPOOF_OS active (%@).",
                  ATSwiftSupportEffectiveOSVersionString());
        }
    });
}

+ (NSString *)compatibilityVersion
{
    return ATOSXFillinsSwiftSupportVersion;
}

+ (BOOL)isSpoofingOSVersion
{
    return ATSwiftSupportIsSpoofingOSVersion();
}

+ (NSString *)effectiveOSVersionString
{
    return ATSwiftSupportEffectiveOSVersionString();
}

@end
