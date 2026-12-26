#import <CoreWLAN/CoreWLAN.h>

#if !defined(CWWiFiClient)
@interface CWWiFiClient : NSObject
+ (CWWiFiClient *)sharedWiFiClient;
+ (NSArray *)interfaceNames;
- (instancetype)init;
- (CWInterface *)interface;
- (CWInterface *)interfaceWithName:(NSString *)interfaceName;
- (NSArray *)interfaces;
- (BOOL)startMonitoringEventWithType:(CWEventType)type error:(NSError **)error;
- (BOOL)stopMonitoringEventWithType:(CWEventType)type error:(NSError **)error;
- (BOOL)stopMonitoringAllEventsAndReturnError:(NSError **)error;
@end
#endif
