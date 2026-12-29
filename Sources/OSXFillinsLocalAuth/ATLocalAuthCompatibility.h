#import <Foundation/Foundation.h>

FOUNDATION_EXPORT NSString * const LAErrorDomain;

typedef NS_ENUM(NSInteger, LAPolicy) {
    LAPolicyDeviceOwnerAuthenticationWithBiometrics = 1,
};

typedef NS_ENUM(NSInteger, LAError) {
    LAErrorAuthenticationFailed = -1,
    LAErrorUserCancel           = -2,
    LAErrorUserFallback         = -3,
    LAErrorSystemCancel         = -4,
    LAErrorPasscodeNotSet       = -5,
    LAErrorTouchIDNotAvailable  = -6,
    LAErrorTouchIDNotEnrolled   = -7,
};

@interface LAContext : NSObject
- (BOOL)canEvaluatePolicy:(LAPolicy)policy error:(NSError **)error;
- (void)evaluatePolicy:(LAPolicy)policy
       localizedReason:(NSString *)localizedReason
                 reply:(void (^)(BOOL success, NSError *error))reply;
@property (nonatomic, copy) NSString *localizedFallbackTitle;
@end
