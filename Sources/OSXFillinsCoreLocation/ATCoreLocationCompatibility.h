#import <CoreLocation/CoreLocation.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, CLRegionState) {
    CLRegionStateUnknown = 0,
    CLRegionStateInside  = 1,
    CLRegionStateOutside = 2,
};
#endif

@interface CLCircularRegion : CLRegion
- (instancetype)initWithCenter:(CLLocationCoordinate2D)center
                        radius:(CLLocationDistance)radius
                    identifier:(NSString *)identifier;
@end

@interface CLRegion (ATOSXFillins)
@property (nonatomic) BOOL notifyOnEntry;
@property (nonatomic) BOOL notifyOnExit;
@end

@interface CLLocationManager (ATOSXFillins)
+ (BOOL)isMonitoringAvailableForClass:(Class)regionClass;
- (void)requestStateForRegion:(CLRegion *)region;
@end
