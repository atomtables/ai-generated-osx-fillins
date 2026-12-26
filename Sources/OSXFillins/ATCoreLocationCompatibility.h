#import <CoreLocation/CoreLocation.h>

#if __MAC_OS_X_VERSION_MIN_REQUIRED < 101000
@interface CLLocationManager (ATOSXFillins)
+ (BOOL)isMonitoringAvailableForClass:(Class)regionClass;
+ (BOOL)regionMonitoringAvailable;
+ (BOOL)regionMonitoringEnabled;
- (void)requestStateForRegion:(CLRegion *)region;
@end

@interface CLRegion (ATOSXFillins)
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate;
@end
#endif
