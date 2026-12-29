#import <CoreWLAN/CoreWLAN.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, CWEventType) {
    CWEventTypeNone                         = 0,
    CWEventTypePowerDidChange               = 1,
    CWEventTypeSSIDDidChange                = 2,
    CWEventTypeBSSIDDidChange               = 3,
    CWEventTypeCountryCodeDidChange         = 4,
    CWEventTypeLinkDidChange                = 5,
    CWEventTypeLinkQualityDidChange         = 6,
    CWEventTypeModeDidChange                = 7,
    CWEventTypeScanCacheUpdated             = 8,
    CWEventTypeUnknown                      = NSIntegerMax,
};

@protocol CWEventDelegate <NSObject>
@optional
- (void)clientConnectionInterrupted;
- (void)clientConnectionInvalidated;
- (void)powerStateDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;
- (void)ssidDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;
- (void)bssidDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;
- (void)countryCodeDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;
- (void)linkDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;
- (void)linkQualityDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName
                                                rssi:(NSInteger)rssi
                                        transmitRate:(double)transmitRate;
- (void)modeDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;
- (void)scanCacheUpdatedForWiFiInterfaceWithName:(NSString *)interfaceName;
@end

@interface CWWiFiClient : NSObject
@property (weak) id<CWEventDelegate> delegate;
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
