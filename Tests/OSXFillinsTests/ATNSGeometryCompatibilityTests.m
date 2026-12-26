#import <XCTest/XCTest.h>

#import "ATNSGeometryCompatibility.h"

@interface ATNSGeometryCompatibilityTests : XCTestCase
@end

@implementation ATNSGeometryCompatibilityTests

- (void)testEdgeInsetsZeroAndEquality
{
    NSEdgeInsets zeroInsets = NSEdgeInsetsMake(0.0, 0.0, 0.0, 0.0);
    NSEdgeInsets nonzeroInsets = NSEdgeInsetsMake(1.0, 2.0, 3.0, 4.0);

    XCTAssertTrue(NSEdgeInsetsEqual(NSEdgeInsetsZero, zeroInsets));
    XCTAssertFalse(NSEdgeInsetsEqual(zeroInsets, nonzeroInsets));
    XCTAssertTrue(NSEdgeInsetsEqual(nonzeroInsets, NSEdgeInsetsMake(1.0, 2.0, 3.0, 4.0)));
}

- (void)testNSValueEdgeInsetsRoundTrip
{
    NSEdgeInsets expectedInsets = NSEdgeInsetsMake(1.0, 2.0, 3.0, 4.0);
    NSValue *value = [NSValue valueWithEdgeInsets:expectedInsets];

    XCTAssertTrue(NSEdgeInsetsEqual(expectedInsets, [value edgeInsetsValue]));
}

@end
