#import "ATCoreLocationCompatibility.h"

@implementation CLLocationManager (ATOSXFillins)
+ (BOOL)isMonitoringAvailableForClass:(Class)regionClass
{
    return regionClass != nil &&
        [CLLocationManager locationServicesEnabled] &&
        ([regionClass isSubclassOfClass:[CLRegion class]]);
}
+ (BOOL)regionMonitoringAvailable
{
    return [CLLocationManager locationServicesEnabled];
}
+ (BOOL)regionMonitoringEnabled
{
    return [CLLocationManager regionMonitoringAvailable];
}
- (void)requestStateForRegion:(CLRegion *)region
{
    if (region == nil) return;
    CLLocation *location = [self location];
    if (location == nil) return;
    CLRegionState state = [region containsCoordinate:[location coordinate]]
        ? CLRegionStateInside : CLRegionStateOutside;
    if ([[self delegate] respondsToSelector:@selector(locationManager:didDetermineState:forRegion:)]) {
        [[self delegate] locationManager:self didDetermineState:state forRegion:region];
    }
}
@end

@implementation CLRegion (ATOSXFillins)
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate
{
    CLLocationCoordinate2D center = [self center];
    CLLocationDistance radius = [self radius];
    CLLocation *centerLocation = [[CLLocation alloc] initWithLatitude:center.latitude
                                                            longitude:center.longitude];
    CLLocation *pointLocation = [[CLLocation alloc] initWithLatitude:coordinate.latitude
                                                           longitude:coordinate.longitude];
    return [centerLocation distanceFromLocation:pointLocation] <= radius;
}
@end
