#import <XCTest/XCTest.h>

#import "ATCoreLocationCompatibility.h"

@interface ATCoreLocationCompatibilityTests : XCTestCase
@end

@implementation ATCoreLocationCompatibilityTests

- (void)testCircularRegionAndMonitoringAvailability
{
    CLLocationCoordinate2D center = CLLocationCoordinate2DMake(37.3318, -122.0312);
    CLCircularRegion *region = [[CLCircularRegion alloc] initWithCenter:center
                                                                 radius:500.0
                                                             identifier:@"test"];
    XCTAssertTrue(region.notifyOnEntry);
    XCTAssertTrue(region.notifyOnExit);
    region.notifyOnEntry = NO;
    XCTAssertFalse(region.notifyOnEntry);

    XCTAssertFalse([CLLocationManager isMonitoringAvailableForClass:[NSObject class]]);
}

@end
