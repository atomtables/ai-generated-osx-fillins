#import "ATLocalAuthCompatibility.h"

NSString * const LAErrorDomain = @"com.apple.LocalAuthentication";

static NSError *ATTouchIDUnavailableError(void)
{
    return [NSError errorWithDomain:LAErrorDomain
                               code:LAErrorTouchIDNotAvailable
                           userInfo:@{ NSLocalizedDescriptionKey :
                                           @"Touch ID / LocalAuthentication is unavailable on OS X 10.9." }];
}

@implementation LAContext

- (BOOL)canEvaluatePolicy:(LAPolicy)policy error:(NSError **)error
{
    (void)policy;
    if (error != NULL) {
        *error = ATTouchIDUnavailableError();
    }
    return NO;
}

- (void)evaluatePolicy:(LAPolicy)policy
       localizedReason:(NSString *)localizedReason
                 reply:(void (^)(BOOL success, NSError *error))reply
{
    (void)policy;
    if (localizedReason == nil || [localizedReason length] == 0) {
        [NSException raise:NSInvalidArgumentException
                    format:@"localizedReason must be a non-empty string."];
    }
    if (reply != nil) {
        NSError *error = ATTouchIDUnavailableError();
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            reply(NO, error);
        });
    }
}

@end
