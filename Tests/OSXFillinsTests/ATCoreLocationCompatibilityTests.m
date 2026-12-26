#import <XCTest/XCTest.h>
#import <CoreLocation/CoreLocation.h>

#import "ATCoreLocationCompatibility.h"

@interface ATCoreLocationCompatibilityTests : XCTestCase
@end

@implementation ATCoreLocationCompatibilityTests
- (void)testCircularRegionContainsCenter
{
    CLLocationCoordinate2D center = CLLocationCoordinate2DMake(37.3318, -122.0312);
    CLCircularRegion *region = [[CLCircularRegion alloc] initWithCenter:center
                                                                radius:100.0
                                                            identifier:@"test"];
    XCTAssertTrue([region containsCoordinate:center]);
}
@end
