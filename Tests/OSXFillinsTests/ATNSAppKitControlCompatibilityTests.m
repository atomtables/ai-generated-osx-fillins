#import <XCTest/XCTest.h>
#import <AppKit/AppKit.h>

#import "ATNSAppKitControlCompatibility.h"

@interface ATNSAppKitControlCompatibilityTests : XCTestCase
@end

@implementation ATNSAppKitControlCompatibilityTests
- (void)testControlExpansionAndSize
{
    NSControl *control = [[NSControl alloc] initWithFrame:NSMakeRect(0, 0, 100, 20)];
    NSRect expanded = [control expansionFrameWithFrame:[control frame]];
    NSSize fitted = [control sizeThatFits:NSMakeSize(120, 30)];

    XCTAssertGreaterThan(NSWidth(expanded), 100.0);
    XCTAssertEqual(120.0, fitted.width);
    XCTAssertEqual(30.0, fitted.height);
}
- (void)testGraphicsContextWithNullContext
{
    XCTAssertNil([NSGraphicsContext graphicsContextWithCGContext:NULL flipped:NO]);
}
@end
