#import "ATCoreWLANCompatibility.h"

#if !AT_SDK_HAS_10_10
@implementation CWWiFiClient

+ (CWWiFiClient *)sharedWiFiClient
{
    static CWWiFiClient *sharedClient = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedClient = [[CWWiFiClient alloc] init];
    });
    return sharedClient;
}

+ (NSArray *)interfaceNames
{
    NSSet *names = [CWInterface interfaceNames];
    return names != nil ? [names allObjects] : @[];
}

- (instancetype)init
{
    return [super init];
}

- (CWInterface *)interface
{
    return [CWInterface interface];
}

- (CWInterface *)interfaceWithName:(NSString *)interfaceName
{
    return [CWInterface interfaceWithName:interfaceName];
}

- (NSArray *)interfaces
{
    NSMutableArray *result = [NSMutableArray array];
    for (NSString *name in [CWWiFiClient interfaceNames]) {
        CWInterface *iface = [CWInterface interfaceWithName:name];
        if (iface != nil) {
            [result addObject:iface];
        }
    }
    return result;
}

- (BOOL)startMonitoringEventWithType:(CWEventType)type error:(NSError **)error
{
    (void)type;
    if (error != NULL) {
        *error = [NSError errorWithDomain:CWErrorDomain
                                     code:kCWNotSupportedErr
                                 userInfo:@{ NSLocalizedDescriptionKey :
                                                 @"CoreWLAN event monitoring is unavailable on OS X 10.9." }];
    }
    return NO;
}

- (BOOL)stopMonitoringEventWithType:(CWEventType)type error:(NSError **)error
{
    (void)type;
    (void)error;
    return YES;
}

- (BOOL)stopMonitoringAllEventsAndReturnError:(NSError **)error
{
    (void)error;
    return YES;
}

@end
#endif
