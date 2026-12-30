#import <XCTest/XCTest.h>

#import "ATNSAppKitCompatibility.h"
#import "ATNSAppKitControlCompatibility.h"
#import "ATNSContainerViewControllers.h"
#import "ATNSGestureRecognizer.h"
#import "ATNSStatusBarAndPathAndAccessibility.h"
#import "ATNSStoryboard.h"
#import "ATNSViewControllerCompatibility.h"
#import "ATNSVisualEffectView.h"

@interface ATNSAppKitCompatibilityTests : XCTestCase
@end

@implementation ATNSAppKitCompatibilityTests

- (void)testLabelColorsAndFonts
{
    XCTAssertNotNil([NSColor labelColor]);
    XCTAssertNotNil([NSColor secondaryLabelColor]);
    XCTAssertNotNil([NSColor tertiaryLabelColor]);
    XCTAssertNotNil([NSColor quaternaryLabelColor]);
    XCTAssertEqualWithAccuracy(NSFontWeightRegular, 0.0, 0.001);
}

- (void)testConstraintActivationUsesCommonAncestor
{
    NSView *root = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 200, 200)];
    NSView *a = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 50, 50)];
    NSView *b = [[NSView alloc] initWithFrame:NSMakeRect(60, 0, 50, 50)];
    [root addSubview:a];
    [root addSubview:b];

    NSLayoutConstraint *c = [NSLayoutConstraint constraintWithItem:a
                                                         attribute:NSLayoutAttributeWidth
                                                         relatedBy:NSLayoutRelationEqual
                                                            toItem:b
                                                         attribute:NSLayoutAttributeWidth
                                                        multiplier:1.0
                                                          constant:0.0];
    c.active = YES;
    XCTAssertTrue(c.isActive);
    c.active = NO;
    XCTAssertFalse(c.isActive);
}

- (void)testVisualEffectAndGesturesAndContainers
{
    NSVisualEffectView *vev = [[NSVisualEffectView alloc] initWithFrame:NSMakeRect(0, 0, 100, 100)];
    vev.material = NSVisualEffectMaterialDark;
    XCTAssertEqual(vev.interiorBackgroundStyle, NSBackgroundStyleDark);
    XCTAssertTrue(vev.allowsVibrancy);

    NSClickGestureRecognizer *click = [[NSClickGestureRecognizer alloc] initWithTarget:nil action:NULL];
    [vev addGestureRecognizer:click];
    XCTAssertEqual(click.view, vev);
    XCTAssertEqual([vev.gestureRecognizers count], (NSUInteger)1);
    [vev removeGestureRecognizer:click];
    XCTAssertNil(click.view);

    NSSplitViewController *splitVC = [[NSSplitViewController alloc] init];
    NSViewController *childVC = [[NSViewController alloc] init];
    childVC.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 100, 100)];
    NSSplitViewItem *item = [NSSplitViewItem splitViewItemWithViewController:childVC];
    [splitVC addSplitViewItem:item];
    XCTAssertEqual([splitVC.splitViewItems count], (NSUInteger)1);
    XCTAssertEqual(childVC.parentViewController, splitVC);
    XCTAssertEqual([splitVC.splitView.subviews count], (NSUInteger)1);
    XCTAssertTrue([splitVC.splitView.subviews containsObject:childVC.view]);

    NSAccessibilityElement *elem = [NSAccessibilityElement accessibilityElementWithRole:NSAccessibilityButtonRole
                                                                                  frame:NSMakeRect(0, 0, 40, 20)
                                                                                  label:@"OK"
                                                                                 parent:vev];
    XCTAssertNotNil(elem);
}

@end
