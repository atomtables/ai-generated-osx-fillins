#import "ATCoreLocationCompatibility.h"

#import <objc/message.h>
#import <objc/runtime.h>

static char ATCLRegionNotifyOnEntryKey;
static char ATCLRegionNotifyOnExitKey;

@implementation CLCircularRegion

- (instancetype)initWithCenter:(CLLocationCoordinate2D)center
                        radius:(CLLocationDistance)radius
                    identifier:(NSString *)identifier
{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return [self initCircularRegionWithCenter:center radius:radius identifier:identifier];
#pragma clang diagnostic pop
}

@end

@implementation CLRegion (ATOSXFillins)

- (BOOL)notifyOnEntry
{
    NSNumber *val = objc_getAssociatedObject(self, &ATCLRegionNotifyOnEntryKey);
    return val != nil ? [val boolValue] : YES;
}

- (void)setNotifyOnEntry:(BOOL)notifyOnEntry
{
    objc_setAssociatedObject(self, &ATCLRegionNotifyOnEntryKey, @(notifyOnEntry), OBJC_ASSOCIATION_RETAIN);
}

- (BOOL)notifyOnExit
{
    NSNumber *val = objc_getAssociatedObject(self, &ATCLRegionNotifyOnExitKey);
    return val != nil ? [val boolValue] : YES;
}

- (void)setNotifyOnExit:(BOOL)notifyOnExit
{
    objc_setAssociatedObject(self, &ATCLRegionNotifyOnExitKey, @(notifyOnExit), OBJC_ASSOCIATION_RETAIN);
}

@end

@implementation CLLocationManager (ATOSXFillins)

+ (BOOL)isMonitoringAvailableForClass:(Class)regionClass
{
    if (regionClass == Nil || ![regionClass isSubclassOfClass:[CLRegion class]]) {
        return NO;
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return [CLLocationManager regionMonitoringAvailable];
#pragma clang diagnostic pop
}

- (void)requestStateForRegion:(CLRegion *)region
{
    if (region == nil) {
        return;
    }
    id delegate = [self delegate];
    SEL selector = @selector(locationManager:didDetermineState:forRegion:);
    if (delegate == nil || ![delegate respondsToSelector:selector]) {
        return;
    }
    CLLocation *location = [self location];
    if (location == nil) {
        return;
    }
    CLRegionState state = [region containsCoordinate:[location coordinate]]
        ? CLRegionStateInside
        : CLRegionStateOutside;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wcast-function-type-mismatch"
    ((void (*)(id, SEL, CLLocationManager *, CLRegionState, CLRegion *))objc_msgSend)(
        delegate, selector, self, state, region);
#pragma clang diagnostic pop
}

@end
