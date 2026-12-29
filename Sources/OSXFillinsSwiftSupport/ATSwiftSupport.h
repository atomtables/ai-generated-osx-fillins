#import <Foundation/Foundation.h>

FOUNDATION_EXPORT NSString * const ATOSXFillinsSwiftSupportVersion;
FOUNDATION_EXPORT BOOL ATSwiftSupportIsSpoofingOSVersion(void);
FOUNDATION_EXPORT NSString *ATSwiftSupportEffectiveOSVersionString(void);

@interface ATSwiftSupport : NSObject
+ (NSString *)compatibilityVersion;
+ (BOOL)isSpoofingOSVersion;
+ (NSString *)effectiveOSVersionString;
@end
