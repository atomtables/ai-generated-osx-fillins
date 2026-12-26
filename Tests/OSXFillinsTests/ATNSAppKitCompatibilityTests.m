#import <XCTest/XCTest.h>
#import <AppKit/AppKit.h>

#import "ATNSAppKitCompatibility.h"

@interface ATNSAppKitCompatibilityTests : XCTestCase
@end

@implementation ATNSAppKitCompatibilityTests
- (void)testLabelColorsAreAvailable
{
    XCTAssertNotNil([NSColor labelColor]);
    XCTAssertNotNil([NSColor secondaryLabelColor]);
    XCTAssertNotNil([NSColor tertiaryLabelColor]);
    XCTAssertNotNil([NSColor quaternaryLabelColor]);
}
- (void)testGestureRecognizerStorage
{
    NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 100, 100)];
    NSGestureRecognizer *gesture = [[NSGestureRecognizer alloc] init];
    [view addGestureRecognizer:gesture];
    [view removeGestureRecognizer:gesture];
}
@end
