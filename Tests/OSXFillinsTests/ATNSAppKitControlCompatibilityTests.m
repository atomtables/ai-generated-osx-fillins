#import <XCTest/XCTest.h>

#import "ATNSAppKitControlCompatibility.h"

@interface ATNSAppKitControlCompatibilityTests : XCTestCase
@end

@implementation ATNSAppKitControlCompatibilityTests

- (void)testSizeThatFitsDoesNotMutateFrame
{
    NSButton *button = [[NSButton alloc] initWithFrame:NSMakeRect(10, 20, 120, 32)];
    NSRect original = [button frame];
    NSSize fit = [button sizeThatFits:NSMakeSize(200, 100)];
    XCTAssertTrue(fit.width >= 0.0 && fit.height >= 0.0);
    XCTAssertEqual(NSEqualRects(original, [button frame]), YES);
}

- (void)testTextFieldPlaceholderAndGraphicsContext
{
    NSTextField *field = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 100, 22)];
    field.placeholderString = @"Search";
    XCTAssertEqualObjects(field.placeholderString, @"Search");

    XCTAssertNil([NSGraphicsContext graphicsContextWithCGContext:NULL flipped:NO]);
}

@end
