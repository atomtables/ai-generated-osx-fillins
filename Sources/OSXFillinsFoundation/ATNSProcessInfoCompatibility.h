#import <Foundation/Foundation.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef struct {
    NSInteger majorVersion;
    NSInteger minorVersion;
    NSInteger patchVersion;
} NSOperatingSystemVersion;
#endif

#if !AT_SDK_HAS_10_10_3
typedef NS_ENUM(NSInteger, NSProcessInfoThermalState) {
    NSProcessInfoThermalStateNominal,
    NSProcessInfoThermalStateFair,
    NSProcessInfoThermalStateSerious,
    NSProcessInfoThermalStateCritical
};
#endif

FOUNDATION_EXPORT NSString * const NSProcessInfoThermalStateDidChangeNotification;

@interface NSProcessInfo (ATOSXFillins)
@property (readonly) NSOperatingSystemVersion operatingSystemVersion;
- (BOOL)isOperatingSystemAtLeastVersion:(NSOperatingSystemVersion)version;
@property (readonly) NSProcessInfoThermalState thermalState;
@end
