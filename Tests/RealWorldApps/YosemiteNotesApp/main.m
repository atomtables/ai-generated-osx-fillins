/*
 * YosemiteNotes — Real-world OS X 10.10-only Cocoa desktop application.
 *
 * Uses authentic Yosemite AppKit UI APIs (NSFullSizeContentViewWindowMask,
 * transparent titlebar, NSTitlebarAccessoryViewController, NSSplitViewController,
 * NSVisualEffectView, NSTabViewController, NSGestureRecognizer, label colors,
 * weighted system fonts, NSLayoutConstraint.activateConstraints,
 * NSStatusBarButton, NSPathControlItem, NSAccessibilityElement) plus SceneKit,
 * SpriteKit, QuartzCore CoreImage features, and NotificationCenter.
 *
 * Supports:
 *   (no args)     Run interactive AppKit GUI event loop.
 *   --self-test   Build the entire UI hierarchy, assert invariants, and exit 0.
 */

#import <Cocoa/Cocoa.h>
#import <NotificationCenter/NotificationCenter.h>
#import <QuartzCore/QuartzCore.h>
#import <SceneKit/SceneKit.h>
#import <SpriteKit/SpriteKit.h>
#import <stdio.h>
#import <string.h>

#define CHECK(cond, msg) do { \
    if (!(cond)) { \
        fprintf(stderr, "FAIL: %s (line %d)\n", (msg), __LINE__); \
        exit(1); \
    } \
} while (0)

@interface NoteEditorViewController : NSViewController
@property (nonatomic, assign) BOOL didLoadCalled;
@property (nonatomic, assign) BOOL willAppearCalled;
@property (nonatomic, assign) BOOL didAppearCalled;
@property (nonatomic, strong) NSTextField *titleLabel;
@property (nonatomic, strong) NSTextField *bodyLabel;
@end

@implementation NoteEditorViewController

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 420, 320)];
    container.wantsLayer = YES;
    self.view = container;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.didLoadCalled = YES;

    self.titleLabel = [[NSTextField alloc] initWithFrame:NSZeroRect];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.editable = NO;
    self.titleLabel.bordered = NO;
    self.titleLabel.drawsBackground = NO;
    self.titleLabel.stringValue = @"Yosemite Notes";
    self.titleLabel.textColor = [NSColor labelColor];
    self.titleLabel.font = [NSFont boldSystemFontOfSize:20.0];

    self.bodyLabel = [[NSTextField alloc] initWithFrame:NSZeroRect];
    self.bodyLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.bodyLabel.editable = NO;
    self.bodyLabel.bordered = NO;
    self.bodyLabel.drawsBackground = NO;
    self.bodyLabel.stringValue = @"Running with authentic OS X 10.10 AppKit APIs.";
    self.bodyLabel.textColor = [NSColor secondaryLabelColor];
    self.bodyLabel.font = [NSFont systemFontOfSize:13.0];

    [self.view addSubview:self.titleLabel];
    [self.view addSubview:self.bodyLabel];

    [NSLayoutConstraint activateConstraints:@[
        [NSLayoutConstraint constraintWithItem:self.titleLabel
                                     attribute:NSLayoutAttributeLeading
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.view
                                     attribute:NSLayoutAttributeLeading
                                    multiplier:1.0
                                      constant:20.0],
        [NSLayoutConstraint constraintWithItem:self.titleLabel
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.view
                                     attribute:NSLayoutAttributeTop
                                    multiplier:1.0
                                      constant:44.0],
        [NSLayoutConstraint constraintWithItem:self.bodyLabel
                                     attribute:NSLayoutAttributeLeading
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.titleLabel
                                     attribute:NSLayoutAttributeLeading
                                    multiplier:1.0
                                      constant:0.0],
        [NSLayoutConstraint constraintWithItem:self.bodyLabel
                                     attribute:NSLayoutAttributeTop
                                     relatedBy:NSLayoutRelationEqual
                                        toItem:self.titleLabel
                                     attribute:NSLayoutAttributeBottom
                                    multiplier:1.0
                                      constant:8.0],
    ]];
}

- (void)viewWillAppear
{
    [super viewWillAppear];
    self.willAppearCalled = YES;
}

- (void)viewDidAppear
{
    [super viewDidAppear];
    self.didAppearCalled = YES;
}

@end

@interface SidebarViewController : NSViewController
@property (nonatomic, assign) NSInteger clickCount;
@property (nonatomic, strong) NSVisualEffectView *vibrancyView;
- (void)handleClick:(NSClickGestureRecognizer *)sender;
@end

@implementation SidebarViewController

- (void)loadView
{
    NSVisualEffectView *vev = [[NSVisualEffectView alloc] initWithFrame:NSMakeRect(0, 0, 200, 320)];
    vev.material = NSVisualEffectMaterialDark;
    vev.blendingMode = NSVisualEffectBlendingModeBehindWindow;
    vev.state = NSVisualEffectStateFollowsWindowActiveState;
    self.vibrancyView = vev;
    self.view = vev;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    NSClickGestureRecognizer *click = [[NSClickGestureRecognizer alloc] initWithTarget:self
                                                                                action:@selector(handleClick:)];
    NSPressGestureRecognizer *press = [[NSPressGestureRecognizer alloc] initWithTarget:self
                                                                                action:@selector(handleClick:)];
    [self.view addGestureRecognizer:click];
    [self.view addGestureRecognizer:press];
}

- (void)handleClick:(__unused NSClickGestureRecognizer *)sender
{
    self.clickCount++;
}

@end

@interface YosemiteNotesDelegate : NSObject <NSApplicationDelegate>
@property (nonatomic, strong) NSWindow *window;
@property (nonatomic, strong) NSSplitViewController *splitVC;
@property (nonatomic, strong) SidebarViewController *sidebarVC;
@property (nonatomic, strong) NoteEditorViewController *editorVC;
@property (nonatomic, strong) NSStatusItem *statusItem;
@property (nonatomic, assign) BOOL selfTestMode;
@end

@implementation YosemiteNotesDelegate

- (void)buildUI
{
    NSUInteger style = NSTitledWindowMask | NSClosableWindowMask |
                       NSResizableWindowMask | NSFullSizeContentViewWindowMask;
    self.window = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 640, 400)
                                              styleMask:style
                                                backing:NSBackingStoreBuffered
                                                  defer:NO];
    self.window.title = @"Yosemite Notes";
    self.window.titlebarAppearsTransparent = YES;
    self.window.titleVisibility = NSWindowTitleHidden;

    NSTitlebarAccessoryViewController *accessory = [[NSTitlebarAccessoryViewController alloc] init];
    accessory.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 120, 22)];
    accessory.layoutAttribute = NSLayoutAttributeRight;
    [self.window addTitlebarAccessoryViewController:accessory];

    self.sidebarVC = [[SidebarViewController alloc] init];
    self.editorVC = [[NoteEditorViewController alloc] init];

    NSTabViewController *tabVC = [[NSTabViewController alloc] init];
    NSTabViewItem *editTab = [NSTabViewItem tabViewItemWithViewController:self.editorVC];
    editTab.label = @"Editor";
    [tabVC addTabViewItem:editTab];

    self.splitVC = [[NSSplitViewController alloc] init];
    NSSplitViewItem *sideItem = [NSSplitViewItem splitViewItemWithViewController:self.sidebarVC];
    NSSplitViewItem *mainItem = [NSSplitViewItem splitViewItemWithViewController:tabVC];
    [self.splitVC addSplitViewItem:sideItem];
    [self.splitVC addSplitViewItem:mainItem];

    self.window.contentViewController = self.splitVC;

    self.statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
    if (self.statusItem.button != nil) {
        self.statusItem.button.title = @"YN";
    }
}

- (void)runSelfTestAndExit
{
    CHECK(self.window != nil, "window is nil");
    CHECK([NSColor labelColor] != nil, "labelColor is nil");
    CHECK([NSColor secondaryLabelColor] != nil, "secondaryLabelColor is nil");
    CHECK([NSColor tertiaryLabelColor] != nil, "tertiaryLabelColor is nil");
    CHECK([NSColor quaternaryLabelColor] != nil, "quaternaryLabelColor is nil");

    /* Trigger lazy view loading & layout */
    (void)self.sidebarVC.view;
    (void)self.editorVC.view;
    [self.window layoutIfNeeded];

    CHECK(self.sidebarVC.vibrancyView.allowsVibrancy, "NSVisualEffectView should allow vibrancy");
    CHECK(self.sidebarVC.view.gestureRecognizers.count == 2, "expected 2 gesture recognizers");
    CHECK(self.splitVC.splitViewItems.count == 2, "expected 2 splitViewItems");
    CHECK(self.editorVC.titleLabel != nil && self.editorVC.bodyLabel != nil, "editor labels missing");

    NSPathControlItem *pathItem = [[NSPathControlItem alloc] init];
    pathItem.title = @"Notes";
    CHECK([pathItem.title isEqualToString:@"Notes"], "NSPathControlItem title mismatch");

    NSAccessibilityElement *axElem = [NSAccessibilityElement accessibilityElementWithRole:NSAccessibilityButtonRole
                                                                                    frame:NSMakeRect(0, 0, 24, 24)
                                                                                    label:@"New Note"
                                                                                   parent:self.window.contentView];
    CHECK(axElem != nil, "NSAccessibilityElement creation failed");

    /* Secondary visual / widget frameworks linked by Yosemite apps */
    CHECK([CIQRCodeFeature class] != Nil, "CIQRCodeFeature missing");
    CHECK([CIRectangleFeature class] != Nil, "CIRectangleFeature missing");

    SCNNode *root = [SCNNode node];
    SCNNode *child = [SCNNode node];
    [root addChildNode:child];
    __block NSUInteger count = 0;
    [root enumerateChildNodesUsingBlock:^(__unused SCNNode *node, __unused BOOL *stop) {
        count++;
    }];
    CHECK(count == 1 && SCNMatrix4IsIdentity(SCNMatrix4Identity), "SceneKit check failed");

    SKShapeNode *circle = [SKShapeNode shapeNodeWithCircleOfRadius:12.0];
    CHECK(circle != nil, "SKShapeNode circle failed");

    NCWidgetController *wc = [NCWidgetController widgetController];
    CHECK(wc != nil, "NCWidgetController returned nil");

    if (self.statusItem != nil) {
        [[NSStatusBar systemStatusBar] removeStatusItem:self.statusItem];
    }

    printf("YosemiteNotes --self-test: ALL CHECKS PASSED\n");
    exit(0);
}

- (void)applicationDidFinishLaunching:(__unused NSNotification *)notification
{
    [self buildUI];
    if (self.selfTestMode) {
        [self runSelfTestAndExit];
    } else {
        [self.window makeKeyAndOrderFront:nil];
    }
}

@end

int main(int argc, const char *argv[])
{
    @autoreleasepool {
        BOOL selfTest = NO;
        for (int i = 1; i < argc; i++) {
            if (strcmp(argv[i], "--self-test") == 0) {
                selfTest = YES;
            }
        }
        NSApplication *app = [NSApplication sharedApplication];
        YosemiteNotesDelegate *delegate = [[YosemiteNotesDelegate alloc] init];
        delegate.selfTestMode = selfTest;
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
