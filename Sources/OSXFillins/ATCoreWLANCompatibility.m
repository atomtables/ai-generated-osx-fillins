#import "ATCoreWLANCompatibility.h"

#import <objc/runtime.h>

#if !defined(CWWiFiClient)
@implementation CWWiFiClient
+ (CWWiFiClient *)sharedWiFiClient
{
    static CWWiFiClient *sharedClient = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ sharedClient = [[CWWiFiClient alloc] init]; });
    return sharedClient;
}
+ (NSArray *)interfaceNames
{
    if ([CWInterface respondsToSelector:@selector(interfaceNames)]) {
        return [CWInterface interfaceNames];
    }
    return @[];
}
- (instancetype)init
{
    return [super init];
}
- (CWInterface *)interface
{
    if ([CWInterface respondsToSelector:@selector(interface)]) {
        return [CWInterface interface];
    }
    NSString *name = [[CWWiFiClient interfaceNames] firstObject];
    return name == nil ? nil : [CWInterface interfaceWithName:name];
}
- (CWInterface *)interfaceWithName:(NSString *)interfaceName
{
    if ([CWInterface respondsToSelector:@selector(interfaceWithName:)]) {
        return [CWInterface interfaceWithName:interfaceName];
    }
    return nil;
}
- (NSArray *)interfaces
{
    NSMutableArray *interfaces = [NSMutableArray array];
    for (NSString *name in [CWWiFiClient interfaceNames]) {
        CWInterface *interface = [self interfaceWithName:name];
        if (interface != nil) [interfaces addObject:interface];
    }
    return interfaces;
}
- (BOOL)startMonitoringEventWithType:(CWEventType)type error:(NSError **)error
{
    if (error != NULL) {
        *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                     code:NSFeatureUnsupportedError
                                 userInfo:@{ NSLocalizedDescriptionKey : @"CoreWLAN event monitoring is unavailable on OS X 10.9." }];
    }
    return NO;
}
- (BOOL)stopMonitoringEventWithType:(CWEventType)type error:(NSError **)error
{
    return YES;
}
- (BOOL)stopMonitoringAllEventsAndReturnError:(NSError **)error
{
    return YES;
}
@end
#endif
