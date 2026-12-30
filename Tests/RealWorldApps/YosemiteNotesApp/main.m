/*
 * YosemiteNotes — Real-world OS X 10.10-only Cocoa desktop application.
 *
 * Black-box OS X 10.10 app compiled strictly against MacOSX10.10.sdk with
 * zero OSXFillins headers or symbols. Provides a full native menu bar,
 * NSStatusItem menu, Notes editor, live SceneKit 3D and SpriteKit 2D views,
 * AppKit gesture & vibrancy lab, and an interactive Framework Lab exercising
 * every shimmed 10.10 framework plus an honest dynamic WebKit/WKWebView probe.
 *
 * Supports:
 *   (no args)     Run interactive AppKit GUI event loop.
 *   --self-test   Build the entire UI hierarchy, run all checks, and exit 0.
 */

#import <Cocoa/Cocoa.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreBluetooth/CoreBluetooth.h>
#import <CoreData/CoreData.h>
#import <CoreLocation/CoreLocation.h>
#import <CoreServices/CoreServices.h>
#import <CoreText/CoreText.h>
#import <CoreWLAN/CoreWLAN.h>
#import <LocalAuthentication/LocalAuthentication.h>
#import <NotificationCenter/NotificationCenter.h>
#import <QuartzCore/QuartzCore.h>
#import <SceneKit/SceneKit.h>
#import <Security/Security.h>
#import <SpriteKit/SpriteKit.h>
#import <dispatch/dispatch.h>
#import <objc/message.h>
#import <pthread/qos.h>
#import <stdio.h>
#import <string.h>

#define CHECK(cond, msg) do { \
    if (!(cond)) { \
        fprintf(stderr, "FAIL: %s (line %d)\n", (msg), __LINE__); \
        exit(1); \
    } \
} while (0)

static NSButton *YNMakeButton(NSString *title, NSRect frame, id target, SEL action)
{
    NSButton *btn = [[NSButton alloc] initWithFrame:frame];
    btn.title = title;
    btn.bezelStyle = NSRoundedBezelStyle;
    btn.target = target;
    btn.action = action;
    btn.font = [NSFont systemFontOfSize:12.0];
    return btn;
}

static NSTextField *YNMakeLabel(NSString *text, NSRect frame, NSFont *font, NSColor *color)
{
    NSTextField *label = [[NSTextField alloc] initWithFrame:frame];
    label.editable = NO;
    label.selectable = NO;
    label.bordered = NO;
    label.drawsBackground = NO;
    label.stringValue = text ?: @"";
    label.font = font ?: [NSFont systemFontOfSize:12.0];
    label.textColor = color ?: [NSColor labelColor];
    return label;
}

/* ========================================================================
 * Model: YNNoteItem
 * ======================================================================== */

@interface YNNoteItem : NSObject
@property (nonatomic, copy) NSString *noteID;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *body;
@property (nonatomic, strong) NSDate *createdAt;
@property (nonatomic, strong) NSDate *updatedAt;
+ (instancetype)noteWithTitle:(NSString *)title body:(NSString *)body;
@end

@implementation YNNoteItem

+ (instancetype)noteWithTitle:(NSString *)title body:(NSString *)body
{
    YNNoteItem *item = [[YNNoteItem alloc] init];
    item.noteID = [[NSUUID UUID] UUIDString];
    item.title = title ?: @"Untitled Note";
    item.body = body ?: @"";
    NSDate *now = [NSDate date];
    item.createdAt = now;
    item.updatedAt = now;
    return item;
}

@end

/* ========================================================================
 * Utility View Controllers (Popover / Sheet / Modal / Legacy WebView)
 * ======================================================================== */

@interface YNInfoPanelViewController : NSViewController
@property (nonatomic, copy) NSString *heading;
@property (nonatomic, copy) NSString *detailText;
@property (nonatomic, assign) BOOL showsDismissButton;
@end

@implementation YNInfoPanelViewController

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 420, 210)];
    container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;

    NSTextField *titleLabel = YNMakeLabel(self.heading ?: @"Info",
                                          NSMakeRect(20, 166, 380, 26),
                                          [NSFont boldSystemFontOfSize:16.0],
                                          [NSColor labelColor]);
    [container addSubview:titleLabel];

    NSScrollView *scroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(20, 52, 380, 108)];
    scroll.hasVerticalScroller = YES;
    scroll.borderType = NSBezelBorder;
    NSTextView *tv = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 360, 104)];
    tv.editable = NO;
    tv.font = [NSFont systemFontOfSize:12.0];
    tv.string = self.detailText ?: @"";
    scroll.documentView = tv;
    [container addSubview:scroll];

    if (self.showsDismissButton) {
        NSButton *done = YNMakeButton(@"Close", NSMakeRect(310, 14, 90, 28), self, @selector(dismissController:));
        done.keyEquivalent = @"\r";
        [container addSubview:done];
    }

    self.view = container;
}

@end

@interface YNLegacyWebPreviewViewController : NSViewController
@property (nonatomic, copy) NSString *htmlString;
@property (nonatomic, strong) NSView *webViewInstance;
@end

@implementation YNLegacyWebPreviewViewController

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 620, 420)];
    NSTextField *titleLabel = YNMakeLabel(@"Legacy WebKit (WebView) Compatibility Preview",
                                          NSMakeRect(16, 384, 588, 24),
                                          [NSFont boldSystemFontOfSize:14.0],
                                          [NSColor labelColor]);
    [container addSubview:titleLabel];

    NSBundle *wkBundle = [NSBundle bundleWithPath:@"/System/Library/Frameworks/WebKit.framework"];
    [wkBundle load];
    Class webViewClass = NSClassFromString(@"WebView");
    if (webViewClass != Nil) {
        NSView *wv = [[webViewClass alloc] initWithFrame:NSMakeRect(16, 52, 588, 322)];
        wv.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        self.webViewInstance = wv;
        [container addSubview:wv];

        SEL mainFrameSel = NSSelectorFromString(@"mainFrame");
        SEL loadHTMLSel = NSSelectorFromString(@"loadHTMLString:baseURL:");
        if ([wv respondsToSelector:mainFrameSel]) {
            id mainFrame = ((id (*)(id, SEL))objc_msgSend)(wv, mainFrameSel);
            if (mainFrame != nil && [mainFrame respondsToSelector:loadHTMLSel]) {
                ((void (*)(id, SEL, NSString *, NSURL *))objc_msgSend)(
                    mainFrame, loadHTMLSel, self.htmlString ?: @"<p>Empty</p>", nil);
            }
        }
    } else {
        NSTextField *fallback = YNMakeLabel(@"Legacy WebView class could not be loaded.",
                                            NSMakeRect(16, 200, 588, 30),
                                            [NSFont systemFontOfSize:13.0],
                                            [NSColor secondaryLabelColor]);
        [container addSubview:fallback];
    }

    NSButton *closeBtn = YNMakeButton(@"Close", NSMakeRect(514, 14, 90, 28), self, @selector(dismissController:));
    closeBtn.keyEquivalent = @"\r";
    [container addSubview:closeBtn];

    self.view = container;
}

@end

/* ========================================================================
 * Tab 1: NoteEditorViewController
 * ======================================================================== */

@class NoteEditorViewController;
@protocol YNNoteEditorDelegate <NSObject>
- (void)noteEditor:(NoteEditorViewController *)editor didUpdateNote:(YNNoteItem *)note;
@end

@interface NoteEditorViewController : NSViewController <NSTextFieldDelegate, NSTextViewDelegate>
@property (nonatomic, weak) id<YNNoteEditorDelegate> editorDelegate;
@property (nonatomic, strong) YNNoteItem *currentNote;
@property (nonatomic, assign) BOOL didLoadCalled;
@property (nonatomic, assign) BOOL willAppearCalled;
@property (nonatomic, assign) BOOL didAppearCalled;
@property (nonatomic, strong) NSTextField *titleLabel;
@property (nonatomic, strong) NSTextField *bodyLabel;
@property (nonatomic, strong) NSPathControl *pathControl;
@property (nonatomic, strong) NSTextView *editorTextView;
@property (nonatomic, strong) NSTextField *statsLabel;
@property (nonatomic, strong) NSTextField *intervalLabel;
@property (nonatomic, strong) NSButton *popoverButton;
@property (nonatomic, strong) NSButton *shareButton;
- (void)displayNote:(YNNoteItem *)note;
@end

@implementation NoteEditorViewController

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        self.title = @"Notes";
    }
    return self;
}

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 700, 560)];
    container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    container.wantsLayer = YES;
    self.view = container;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.didLoadCalled = YES;

    NSView *v = self.view;
    CGFloat w = NSWidth(v.bounds);
    CGFloat h = NSHeight(v.bounds);

    self.titleLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, h - 54, w - 40, 32)];
    self.titleLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    self.titleLabel.editable = YES;
    self.titleLabel.bordered = NO;
    self.titleLabel.drawsBackground = NO;
    self.titleLabel.focusRingType = NSFocusRingTypeNone;
    self.titleLabel.placeholderString = @"Note title...";
    self.titleLabel.stringValue = @"Yosemite Notes";
    self.titleLabel.textColor = [NSColor labelColor];
    self.titleLabel.font = [NSFont boldSystemFontOfSize:20.0];
    self.titleLabel.delegate = self;
    [v addSubview:self.titleLabel];

    self.bodyLabel = YNMakeLabel(@"Running with authentic OS X 10.10 AppKit APIs.",
                                 NSMakeRect(20, h - 76, w - 40, 18),
                                 [NSFont systemFontOfSize:12.0],
                                 [NSColor secondaryLabelColor]);
    self.bodyLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:self.bodyLabel];

    self.pathControl = [[NSPathControl alloc] initWithFrame:NSMakeRect(20, h - 104, w - 40, 22)];
    self.pathControl.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    self.pathControl.pathStyle = NSPathStyleStandard;
    [v addSubview:self.pathControl];

    NSScrollView *scroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(20, 52, w - 40, h - 166)];
    scroll.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    scroll.hasVerticalScroller = YES;
    scroll.borderType = NSBezelBorder;

    self.editorTextView = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, w - 60, h - 170)];
    self.editorTextView.autoresizingMask = NSViewWidthSizable;
    self.editorTextView.richText = NO;
    self.editorTextView.font = [NSFont systemFontOfSize:13.0];
    self.editorTextView.textContainerInset = NSMakeSize(8.0, 8.0);
    self.editorTextView.allowsUndo = YES;
    self.editorTextView.delegate = self;
    scroll.documentView = self.editorTextView;
    [v addSubview:scroll];

    self.statsLabel = YNMakeLabel(@"0 words, 0 chars",
                                  NSMakeRect(20, 18, 170, 20),
                                  [NSFont systemFontOfSize:11.0],
                                  [NSColor tertiaryLabelColor]);
    self.statsLabel.autoresizingMask = NSViewMaxXMargin | NSViewMaxYMargin;
    [v addSubview:self.statsLabel];

    self.intervalLabel = YNMakeLabel(@"",
                                     NSMakeRect(190, 18, MAX(120.0, w - 538.0), 20),
                                     [NSFont systemFontOfSize:11.0],
                                     [NSColor quaternaryLabelColor]);
    self.intervalLabel.autoresizingMask = NSViewWidthSizable | NSViewMaxYMargin;
    [v addSubview:self.intervalLabel];

    self.popoverButton = YNMakeButton(@"Note Info Popover",
                                      NSMakeRect(w - 340, 12, 146, 28),
                                      self,
                                      @selector(showInfoPopover:));
    self.popoverButton.autoresizingMask = NSViewMinXMargin | NSViewMaxYMargin;
    [v addSubview:self.popoverButton];

    self.shareButton = YNMakeButton(@"Share / Activity Sheet",
                                    NSMakeRect(w - 186, 12, 168, 28),
                                    self,
                                    @selector(showShareSheet:));
    self.shareButton.autoresizingMask = NSViewMinXMargin | NSViewMaxYMargin;
    [v addSubview:self.shareButton];

    if (self.currentNote != nil) {
        [self displayNote:self.currentNote];
    } else {
        [self updatePathItemsForTitle:@"Yosemite Notes"];
        [self updateStats];
    }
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

- (void)updatePathItemsForTitle:(NSString *)noteTitle
{
    NSPathControlItem *rootItem = [[NSPathControlItem alloc] init];
    rootItem.title = @"YosemiteNotes";
    NSPathControlItem *folderItem = [[NSPathControlItem alloc] init];
    folderItem.title = @"Notes";
    NSPathControlItem *docItem = [[NSPathControlItem alloc] init];
    docItem.title = (noteTitle.length > 0) ? noteTitle : @"Untitled";
    self.pathControl.pathItems = @[ rootItem, folderItem, docItem ];
}

- (void)updateStats
{
    NSString *body = self.editorTextView.string ?: @"";
    NSUInteger charCount = body.length;
    NSArray *tokens = [body componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSUInteger wordCount = 0;
    for (NSString *t in tokens) {
        if (t.length > 0) wordCount++;
    }
    self.statsLabel.stringValue = [NSString stringWithFormat:@"%lu words, %lu chars",
                                   (unsigned long)wordCount, (unsigned long)charCount];

    NSDate *from = self.currentNote.createdAt ?: [NSDate date];
    NSDate *to = self.currentNote.updatedAt ?: [NSDate date];
    NSDateIntervalFormatter *fmt = [[NSDateIntervalFormatter alloc] init];
    fmt.dateStyle = NSDateIntervalFormatterShortStyle;
    fmt.timeStyle = NSDateIntervalFormatterShortStyle;
    NSString *interval = [fmt stringFromDate:from toDate:to] ?: @"";
    self.intervalLabel.stringValue = [NSString stringWithFormat:@"Edited: %@", interval];
}

- (void)displayNote:(YNNoteItem *)note
{
    self.currentNote = note;
    if (!self.isViewLoaded) {
        return;
    }
    if (note != nil) {
        self.titleLabel.stringValue = note.title ?: @"";
        self.editorTextView.string = note.body ?: @"";
        self.bodyLabel.stringValue = [NSString stringWithFormat:@"Note ID: %@", [note.noteID substringToIndex:MIN((NSUInteger)8, note.noteID.length)]];
        [self updatePathItemsForTitle:note.title];
    } else {
        self.titleLabel.stringValue = @"";
        self.editorTextView.string = @"";
        self.bodyLabel.stringValue = @"Select or create a note in the sidebar.";
        [self updatePathItemsForTitle:@"None"];
    }
    [self updateStats];
}

- (void)controlTextDidChange:(__unused NSNotification *)obj
{
    if (self.currentNote == nil) {
        return;
    }
    self.currentNote.title = self.titleLabel.stringValue;
    self.currentNote.updatedAt = [NSDate date];
    [self updatePathItemsForTitle:self.currentNote.title];
    [self updateStats];
    [self.editorDelegate noteEditor:self didUpdateNote:self.currentNote];
}

- (void)textDidChange:(__unused NSNotification *)notification
{
    if (self.currentNote == nil) {
        return;
    }
    self.currentNote.body = self.editorTextView.string ?: @"";
    self.currentNote.updatedAt = [NSDate date];
    [self updateStats];
    [self.editorDelegate noteEditor:self didUpdateNote:self.currentNote];
}

- (void)showInfoPopover:(id)sender
{
    NSView *anchor = [sender isKindOfClass:[NSView class]] ? (NSView *)sender : self.popoverButton;
    NSString *title = self.currentNote.title ?: @"Untitled";
    NSUInteger len = (self.currentNote.body ?: @"").length;

    NSLengthFormatter *lenFmt = [[NSLengthFormatter alloc] init];
    NSString *sampleLen = [lenFmt stringFromMeters:42.5];

    YNInfoPanelViewController *infoVC = [[YNInfoPanelViewController alloc] init];
    infoVC.preferredContentSize = NSMakeSize(380, 170);
    infoVC.heading = @"Note Inspector (10.10 Popover)";
    infoVC.showsDismissButton = NO;
    infoVC.detailText = [NSString stringWithFormat:
        @"Title: %@\n"
         "ID: %@\n"
         "Length: %lu characters\n"
         "NSPathControl items: %lu\n"
         "NSLengthFormatter sample: %@\n"
         "Created: %@\n"
         "Updated: %@",
        title,
        self.currentNote.noteID ?: @"N/A",
        (unsigned long)len,
        (unsigned long)self.pathControl.pathItems.count,
        sampleLen ?: @"N/A",
        self.currentNote.createdAt ?: @"",
        self.currentNote.updatedAt ?: @""];

    [self presentViewController:infoVC
        asPopoverRelativeToRect:anchor.bounds
                         ofView:anchor
                  preferredEdge:NSMaxYEdge
                       behavior:NSPopoverBehaviorTransient];
}

- (void)showShareSheet:(__unused id)sender
{
    NSString *title = self.currentNote.title ?: @"Yosemite Note";
    NSString *body = self.currentNote.body ?: @"";

    NSUserActivity *activity = [[NSUserActivity alloc] initWithActivityType:@"com.example.YosemiteNotes.edit"];
    activity.title = title;
    [activity addUserInfoEntriesFromDictionary:@{ @"noteID" : self.currentNote.noteID ?: @"none" }];

    NSItemProvider *provider = [[NSItemProvider alloc] initWithItem:body
                                                     typeIdentifier:(__bridge NSString *)kUTTypeUTF8PlainText];
    NSExtensionItem *extItem = [[NSExtensionItem alloc] init];
    extItem.attributedTitle = [[NSAttributedString alloc] initWithString:title];
    extItem.attributedContentText = [[NSAttributedString alloc] initWithString:body];
    extItem.attachments = @[ provider ];

    NSURLComponents *comps = [[NSURLComponents alloc] initWithString:@"https://example.com/yosemitenotes"];
    comps.queryItems = @[
        [NSURLQueryItem queryItemWithName:@"note" value:title],
        [NSURLQueryItem queryItemWithName:@"len" value:[NSString stringWithFormat:@"%lu", (unsigned long)body.length]],
    ];

    YNInfoPanelViewController *sheetVC = [[YNInfoPanelViewController alloc] init];
    sheetVC.preferredContentSize = NSMakeSize(420, 210);
    sheetVC.heading = @"Share / NSUserActivity Sheet";
    sheetVC.showsDismissButton = YES;
    sheetVC.detailText = [NSString stringWithFormat:
        @"NSUserActivity type: %@\n"
         "NSUserActivity userInfo: %@\n"
         "NSExtensionItem title: %@\n"
         "NSItemProvider conforms to kUTTypePlainText: %@\n"
         "NSURLComponents link:\n%@",
        activity.activityType,
        activity.userInfo,
        extItem.attributedTitle.string ?: @"",
        [provider hasItemConformingToTypeIdentifier:(__bridge NSString *)kUTTypePlainText] ? @"YES" : @"NO",
        comps.string ?: @""];
    [activity invalidate];

    [self presentViewControllerAsSheet:sheetVC];
}

@end

/* ========================================================================
 * Tab 2: FrameworkLabViewController
 * ======================================================================== */

@interface FrameworkLabViewController : NSViewController
@property (nonatomic, strong) NSTextView *logView;
@property (nonatomic, strong) NSTextField *summaryLabel;
@property (nonatomic, strong) NSMutableString *bufferedLog;
- (BOOL)runAllTestsWithReset:(BOOL)reset;
- (BOOL)testFoundationAndSystem;
- (BOOL)testNotificationCenter;
- (BOOL)testWebKit;
- (BOOL)testLocalAuth;
- (BOOL)testCoreData;
- (BOOL)testAVFoundation;
- (BOOL)testCoreLocation;
- (BOOL)testCoreWLAN;
- (BOOL)testCoreBluetooth;
- (BOOL)testCoreImage;
- (BOOL)testCoreServicesTextSecurity;
@end

@implementation FrameworkLabViewController

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        self.title = @"Framework Lab";
        self.bufferedLog = [NSMutableString string];
    }
    return self;
}

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 700, 560)];
    container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.view = container;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    NSView *v = self.view;
    CGFloat w = NSWidth(v.bounds);
    CGFloat h = NSHeight(v.bounds);

    NSTextField *header = YNMakeLabel(@"Shimmed OS X 10.10 Framework Testbed",
                                      NSMakeRect(16, h - 38, w - 32, 24),
                                      [NSFont boldSystemFontOfSize:15.0],
                                      [NSColor labelColor]);
    header.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:header];

    self.summaryLabel = YNMakeLabel(@"Click any framework button or Run All Tests.",
                                    NSMakeRect(16, h - 58, w - 32, 18),
                                    [NSFont systemFontOfSize:12.0],
                                    [NSColor secondaryLabelColor]);
    self.summaryLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:self.summaryLabel];

    NSArray *row1 = @[
        @[ @"Run All Tests",          @"actionRunAll:" ],
        @[ @"Foundation & System",    @"actionFoundation:" ],
        @[ @"NotificationCenter (NC)",@"actionNC:" ],
        @[ @"WebKit (WK / Legacy)",   @"actionWebKit:" ],
    ];
    NSArray *row2 = @[
        @[ @"LocalAuth (LA)",         @"actionLocalAuth:" ],
        @[ @"CoreData",               @"actionCoreData:" ],
        @[ @"AVFoundation",           @"actionAVF:" ],
        @[ @"CoreLocation",           @"actionCoreLocation:" ],
    ];
    NSArray *row3 = @[
        @[ @"CoreWLAN",               @"actionCoreWLAN:" ],
        @[ @"CoreBluetooth",          @"actionCoreBluetooth:" ],
        @[ @"CoreImage",              @"actionCoreImage:" ],
        @[ @"CoreServices/Text/Sec",  @"actionCoreServices:" ],
    ];
    NSArray *row4 = @[
        @[ @"Preview Legacy WebView", @"actionPreviewLegacyWebView:" ],
        @[ @"Clear Log",              @"actionClearLog:" ],
    ];

    NSArray *rows = @[ row1, row2, row3, row4 ];
    CGFloat startY = h - 94;
    for (NSUInteger r = 0; r < rows.count; r++) {
        NSArray *cols = rows[r];
        CGFloat btnW = (r == 3) ? 185.0 : 162.0;
        CGFloat x = 16.0;
        for (NSArray *spec in cols) {
            SEL sel = NSSelectorFromString(spec[1]);
            NSButton *btn = YNMakeButton(spec[0], NSMakeRect(x, startY - (CGFloat)r * 32.0, btnW, 26), self, sel);
            btn.autoresizingMask = NSViewMaxXMargin | NSViewMinYMargin;
            [v addSubview:btn];
            x += btnW + 6.0;
        }
    }

    CGFloat logTop = startY - 3.0 * 32.0 - 14.0;
    NSScrollView *scroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(16, 16, w - 32, MAX(120.0, logTop - 16.0))];
    scroll.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    scroll.hasVerticalScroller = YES;
    scroll.borderType = NSBezelBorder;

    self.logView = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, w - 52, MAX(120.0, logTop - 20.0))];
    self.logView.autoresizingMask = NSViewWidthSizable;
    self.logView.editable = NO;
    self.logView.font = [NSFont userFixedPitchFontOfSize:11.5];
    self.logView.textContainerInset = NSMakeSize(6.0, 6.0);
    self.logView.string = self.bufferedLog;
    scroll.documentView = self.logView;
    [v addSubview:scroll];
}

- (void)appendLog:(NSString *)line
{
    NSString *full = [line stringByAppendingString:@"\n"];
    [self.bufferedLog appendString:full];
    if (self.logView != nil) {
        self.logView.string = self.bufferedLog;
        [self.logView scrollRangeToVisible:NSMakeRange(self.bufferedLog.length, 0)];
    }
}

- (void)clearLog
{
    [self.bufferedLog setString:@""];
    if (self.logView != nil) {
        self.logView.string = @"";
    }
}

- (BOOL)testFoundationAndSystem
{
    [self appendLog:@"--- Foundation & System ---"];
    NSOperatingSystemVersion osVer = [NSProcessInfo processInfo].operatingSystemVersion;
    NSOperatingSystemVersion req = { 10, 9, 0 };
    BOOL atLeast109 = [[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:req];
    [self appendLog:[NSString stringWithFormat:@"[INFO] NSProcessInfo.operatingSystemVersion = %ld.%ld.%ld (isAtLeast 10.9 = %@)",
                     (long)osVer.majorVersion, (long)osVer.minorVersion, (long)osVer.patchVersion,
                     atLeast109 ? @"YES" : @"NO"]];

    BOOL strOk = [@"Yosemite Notes" containsString:@"Notes"] &&
                 [@"Yosemite Notes" localizedCaseInsensitiveContainsString:@"yosemite"];

    NSURLComponents *comps = [[NSURLComponents alloc] initWithString:@"https://example.com/notes"];
    comps.queryItems = @[ [NSURLQueryItem queryItemWithName:@"fw" value:@"foundation"] ];
    BOOL urlOk = (comps.queryItems.count == 1 && [comps.string containsString:@"fw=foundation"]);

    NSLengthFormatter *lf = [[NSLengthFormatter alloc] init];
    NSMassFormatter *mf = [[NSMassFormatter alloc] init];
    NSEnergyFormatter *ef = [[NSEnergyFormatter alloc] init];
    NSDateComponents *dc = [[NSDateComponents alloc] init];
    dc.hour = 1;
    dc.minute = 25;
    NSString *dcStr = [NSDateComponentsFormatter localizedStringFromDateComponents:dc
                                                                        unitsStyle:NSDateComponentsFormatterUnitsStyleAbbreviated];
    NSDateIntervalFormatter *ivf = [[NSDateIntervalFormatter alloc] init];
    ivf.dateStyle = NSDateIntervalFormatterShortStyle;
    NSString *ivStr = [ivf stringFromDate:[NSDate date] toDate:[NSDate dateWithTimeIntervalSinceNow:3600]];
    [self appendLog:[NSString stringWithFormat:@"[INFO] Formatters: %@ | %@ | %@ | %@ | %@",
                     [lf stringFromMeters:100.0] ?: @"nil",
                     [mf stringFromKilograms:2.5] ?: @"nil",
                     [ef stringFromJoules:4184.0] ?: @"nil",
                     dcStr ?: @"nil",
                     ivStr ?: @"nil"]];

    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    queue.qualityOfService = NSQualityOfServiceUserInitiated;
    BOOL qosQueueOk = (queue.qualityOfService == NSQualityOfServiceUserInitiated);

    NSBackgroundActivityScheduler *sched = [[NSBackgroundActivityScheduler alloc] initWithIdentifier:@"com.example.YosemiteNotes.bg"];
    BOOL schedOk = [sched.identifier isEqualToString:@"com.example.YosemiteNotes.bg"];
    [sched invalidate];

    NSUserActivity *act = [[NSUserActivity alloc] initWithActivityType:@"com.example.YosemiteNotes.test"];
    [act addUserInfoEntriesFromDictionary:@{ @"tab" : @"lab" }];
    BOOL actOk = [act.userInfo[@"tab"] isEqualToString:@"lab"];
    [act invalidate];

    NSItemProvider *provider = [[NSItemProvider alloc] initWithItem:@"hello"
                                                     typeIdentifier:(__bridge NSString *)kUTTypeUTF8PlainText];
    NSExtensionItem *ext = [[NSExtensionItem alloc] init];
    ext.attachments = @[ provider ];
    BOOL extOk = [provider hasItemConformingToTypeIdentifier:(__bridge NSString *)kUTTypePlainText] && ext.attachments.count == 1;

    NSInputStream *inStream = nil;
    NSOutputStream *outStream = nil;
    [NSStream getBoundStreamsWithBufferSize:1024 inputStream:&inStream outputStream:&outStream];
    BOOL streamOk = (inStream != nil && outStream != nil);

    qos_class_t selfQoS = qos_class_self();
    __block BOOL blockRan = NO;
    dispatch_block_t blk = dispatch_block_create(0, ^{ blockRan = YES; });
    if (blk != NULL) {
        blk();
    }
    BOOL sysOk = (atLeast109 && blockRan);
    [self appendLog:[NSString stringWithFormat:@"[INFO] qos_class_self()=0x%x, dispatch_block_create ran=%@",
                     (unsigned)selfQoS, blockRan ? @"YES" : @"NO"]];

    BOOL ok = (strOk && urlOk && dcStr != nil && ivStr != nil && qosQueueOk && schedOk && actOk && extOk && streamOk && sysOk);
    [self appendLog:ok ? @"[PASS] Foundation & System checks passed." : @"[FAIL] Foundation & System check failed."];
    return ok;
}

- (BOOL)testNotificationCenter
{
    [self appendLog:@"--- NotificationCenter (NC) ---"];
    NCWidgetController *wc = [NCWidgetController widgetController];
    [wc setHasContent:YES forWidgetWithBundleIdentifier:@"com.example.YosemiteNotes.today"];

    NCWidgetListViewController *listVC = [[NCWidgetListViewController alloc] init];
    listVC.contents = @[ @"Item A", @"Item B" ];
    listVC.minimumVisibleRowCount = 2;
    listVC.hasDividerLines = YES;
    listVC.editing = YES;
    listVC.showsAddButtonWhenEditing = YES;
    NSViewController *rowVC = [listVC viewControllerAtRow:0 makeIfNecessary:YES];
    NSUInteger rowIdx = [listVC rowForViewController:rowVC];

    NCWidgetSearchViewController *searchVC = [[NCWidgetSearchViewController alloc] init];
    searchVC.searchDescription = @"Search Notes";
    searchVC.searchResultsPlaceholderString = @"No matches";
    searchVC.searchResultKeyPath = @"description";
    searchVC.searchResults = @[ @"Welcome" ];

    BOOL ok = (wc != nil &&
               listVC.contents.count == 2 &&
               listVC.minimumVisibleRowCount == 2 &&
               listVC.hasDividerLines &&
               listVC.editing &&
               listVC.showsAddButtonWhenEditing &&
               (rowIdx == NSNotFound || rowIdx == 0) &&
               [searchVC.searchDescription isEqualToString:@"Search Notes"] &&
               searchVC.searchResults.count == 1);

    [self appendLog:[NSString stringWithFormat:@"[INFO] NCWidgetController=%@ listContents=%lu row0=%@ rowIdx=%lu searchResults=%lu",
                     wc ? @"OK" : @"nil",
                     (unsigned long)listVC.contents.count,
                     rowVC ? NSStringFromClass([rowVC class]) : @"nil",
                     (unsigned long)rowIdx,
                     (unsigned long)searchVC.searchResults.count]];
    [self appendLog:@"[INFO] Note: Live Today Widget hosting requires OS X 10.10 PlugInKit daemon."];
    [self appendLog:ok ? @"[PASS] NotificationCenter link & API checks passed." : @"[FAIL] NotificationCenter check failed."];
    return ok;
}

- (BOOL)testWebKit
{
    [self appendLog:@"--- WebKit (WKWebView / Legacy WebView) ---"];
    NSBundle *wkBundle = [NSBundle bundleWithPath:@"/System/Library/Frameworks/WebKit.framework"];
    BOOL loaded = [wkBundle load];
    Class wkWebViewCls = NSClassFromString(@"WKWebView");
    Class legacyWebViewCls = NSClassFromString(@"WebView");

    [self appendLog:[NSString stringWithFormat:@"[INFO] WebKit.framework loaded=%@ (bundle=%@)",
                     loaded ? @"YES" : @"NO", wkBundle.bundleIdentifier ?: @"unknown"]];
    if (wkWebViewCls != Nil) {
        [self appendLog:@"[PASS] WKWebView class is available (native OS X 10.10+ WebKit2)."];
    } else {
        [self appendLog:@"[UNSUPPORTED] WKWebView unavailable: WebKit2 multi-process XPC is intentionally not shimmed on OS X 10.9."];
    }
    if (legacyWebViewCls != Nil) {
        [self appendLog:[NSString stringWithFormat:@"[PASS] Legacy WebView class available (%@). Use 'Preview Legacy WebView' button.",
                         NSStringFromClass(legacyWebViewCls)]];
    } else {
        [self appendLog:@"[FAIL] Legacy WebView class not found."];
    }
    return (loaded && legacyWebViewCls != Nil);
}

- (BOOL)testLocalAuth
{
    [self appendLog:@"--- LocalAuthentication (LA) ---"];
    LAContext *ctx = [[LAContext alloc] init];
    NSError *err = nil;
    LAPolicy bioPolicy = (LAPolicy)kLAPolicyDeviceOwnerAuthenticationWithBiometrics;
    BOOL canEval = [ctx canEvaluatePolicy:bioPolicy error:&err];
    [self appendLog:[NSString stringWithFormat:@"[INFO] canEvaluatePolicy=%@ domain=%@ code=%ld (%@)",
                     canEval ? @"YES" : @"NO",
                     err.domain ?: @"none",
                     (long)err.code,
                     err.localizedDescription ?: @""]];

    __block BOOL replyCalled = NO;
    __block BOOL replySuccess = NO;
    __block NSInteger replyCode = 0;
    dispatch_semaphore_t sem = dispatch_semaphore_create(0);
    [ctx evaluatePolicy:bioPolicy
        localizedReason:@"Authenticate YosemiteNotes"
                  reply:^(BOOL success, NSError *replyErr) {
        replyCalled = YES;
        replySuccess = success;
        replyCode = replyErr.code;
        dispatch_semaphore_signal(sem);
    }];
    long waitRc = dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)));
    BOOL ok = (waitRc == 0 && replyCalled &&
               (canEval || (err != nil && [err.domain isEqualToString:@kLAErrorDomain] && err.code == LAErrorTouchIDNotAvailable && !replySuccess && replyCode == LAErrorTouchIDNotAvailable)));
    [self appendLog:ok ? @"[PASS] LocalAuthentication returned honest Touch ID status." : @"[FAIL] LocalAuthentication check failed."];
    return ok;
}

- (BOOL)testCoreData
{
    [self appendLog:@"--- CoreData ---"];
    NSEntityDescription *entity = [[NSEntityDescription alloc] init];
    entity.name = @"NoteRecord";
    entity.managedObjectClassName = @"NSManagedObject";

    NSAttributeDescription *titleAttr = [[NSAttributeDescription alloc] init];
    titleAttr.name = @"title";
    titleAttr.attributeType = NSStringAttributeType;
    titleAttr.optional = YES;

    NSAttributeDescription *flaggedAttr = [[NSAttributeDescription alloc] init];
    flaggedAttr.name = @"flagged";
    flaggedAttr.attributeType = NSBooleanAttributeType;
    flaggedAttr.defaultValue = @NO;

    entity.properties = @[ titleAttr, flaggedAttr ];

    NSManagedObjectModel *model = [[NSManagedObjectModel alloc] init];
    model.entities = @[ entity ];

    NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
    psc.name = @"YosemiteNotesPSC";
    NSError *storeErr = nil;
    NSPersistentStore *store = [psc addPersistentStoreWithType:NSInMemoryStoreType
                                                 configuration:nil
                                                           URL:nil
                                                       options:nil
                                                         error:&storeErr];
    if (store == nil) {
        [self appendLog:[NSString stringWithFormat:@"[FAIL] In-memory store failed: %@", storeErr]];
        return NO;
    }

    __block BOOL pscRan = NO;
    [psc performBlockAndWait:^{ pscRan = YES; }];

    NSManagedObjectContext *moc = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
    moc.name = @"YosemiteNotesMOC";
    moc.persistentStoreCoordinator = psc;

    __block NSInteger updatedCount = -1;
    __block NSInteger fetchedFlagged = -1;
    __block NSError *batchErr = nil;
    __block NSError *asyncErr = nil;
    dispatch_semaphore_t sem = dispatch_semaphore_create(0);

    [moc performBlockAndWait:^{
        for (int i = 1; i <= 3; i++) {
            NSManagedObject *obj = [NSEntityDescription insertNewObjectForEntityForName:@"NoteRecord" inManagedObjectContext:moc];
            [obj setValue:[NSString stringWithFormat:@"Note %d", i] forKey:@"title"];
            [obj setValue:@NO forKey:@"flagged"];
        }
        [moc save:nil];

        NSBatchUpdateRequest *batch = [NSBatchUpdateRequest batchUpdateRequestWithEntityName:@"NoteRecord"];
        batch.propertiesToUpdate = @{ @"flagged" : @YES };
        batch.resultType = NSUpdatedObjectsCountResultType;
        NSBatchUpdateResult *res = (NSBatchUpdateResult *)[moc executeRequest:batch error:&batchErr];
        if (res != nil && [res.result respondsToSelector:@selector(integerValue)]) {
            updatedCount = [res.result integerValue];
        }

        NSFetchRequest *fetch = [NSFetchRequest fetchRequestWithEntityName:@"NoteRecord"];
        fetch.predicate = [NSPredicate predicateWithFormat:@"flagged == YES"];
        NSAsynchronousFetchRequest *asyncReq =
            [[NSAsynchronousFetchRequest alloc] initWithFetchRequest:fetch
                                                     completionBlock:^(NSAsynchronousFetchResult *asyncResult) {
            asyncErr = asyncResult.operationError;
            fetchedFlagged = (NSInteger)asyncResult.finalResult.count;
            dispatch_semaphore_signal(sem);
        }];
        [moc executeRequest:asyncReq error:&asyncErr];
    }];

    long waitRc = dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)));
    BOOL ok = (pscRan && batchErr == nil && asyncErr == nil && waitRc == 0 && updatedCount == 3 && fetchedFlagged == 3);
    [self appendLog:[NSString stringWithFormat:@"[INFO] psc=%@ moc=%@ updatedCount=%ld asyncFetched=%ld",
                     psc.name, moc.name, (long)updatedCount, (long)fetchedFlagged]];
    [self appendLog:ok ? @"[PASS] CoreData batch update & async fetch passed." : @"[FAIL] CoreData check failed."];
    return ok;
}

- (BOOL)testAVFoundation
{
    [self appendLog:@"--- AVFoundation ---"];
    NSString *ident = [AVMetadataItem identifierForKey:@"title" keySpace:@"comn"];
    NSString *ks = [AVMetadataItem keySpaceForIdentifier:ident];
    id key = [AVMetadataItem keyForIdentifier:ident];
    NSArray *filtered = [AVMetadataItem metadataItemsFromArray:@[] filteredByIdentifier:AVMetadataCommonIdentifierTitle];
    BOOL ok = (ident != nil &&
               [ks isEqualToString:@"comn"] &&
               [key isEqual:@"title"] &&
               AVMetadataKeySpaceIcy != nil &&
               AVMetadataCommonIdentifierTitle != nil &&
               filtered != nil);
    [self appendLog:[NSString stringWithFormat:@"[INFO] ident=%@ ks=%@ key=%@ icy=%@ commonTitle=%@",
                     ident, ks, key, AVMetadataKeySpaceIcy, AVMetadataCommonIdentifierTitle]];
    [self appendLog:ok ? @"[PASS] AVFoundation metadata identifier checks passed." : @"[FAIL] AVFoundation check failed."];
    return ok;
}

- (BOOL)testCoreLocation
{
    [self appendLog:@"--- CoreLocation ---"];
    CLLocationCoordinate2D center = CLLocationCoordinate2DMake(37.7749, -122.4194);
    CLCircularRegion *region = [[CLCircularRegion alloc] initWithCenter:center radius:500.0 identifier:@"SF"];
    region.notifyOnEntry = YES;
    region.notifyOnExit = NO;
    BOOL inside = [region containsCoordinate:center];
    BOOL outside = ![region containsCoordinate:CLLocationCoordinate2DMake(34.0522, -118.2437)];
    BOOL monAvail = [CLLocationManager isMonitoringAvailableForClass:[CLCircularRegion class]];
    BOOL ok = (region != nil && inside && outside && region.notifyOnEntry && !region.notifyOnExit);
    [self appendLog:[NSString stringWithFormat:@"[INFO] CLCircularRegion(SF) inside=%@ outside=%@ monitoringAvailable=%@",
                     inside ? @"YES" : @"NO", outside ? @"YES" : @"NO", monAvail ? @"YES" : @"NO"]];
    [self appendLog:ok ? @"[PASS] CoreLocation region checks passed." : @"[FAIL] CoreLocation check failed."];
    return ok;
}

- (BOOL)testCoreWLAN
{
    [self appendLog:@"--- CoreWLAN ---"];
    CWWiFiClient *client = [CWWiFiClient sharedWiFiClient];
    NSArray *names = [CWWiFiClient interfaceNames];
    NSArray *ifaces = [client interfaces];
    CWInterface *primary = [client interface];
    NSError *monErr = nil;
    BOOL started = [client startMonitoringEventWithType:CWEventTypeSSIDDidChange error:&monErr];

    [self appendLog:[NSString stringWithFormat:@"[INFO] interfaces=%@ (%lu) primary=%@ ssid=%@",
                     names, (unsigned long)ifaces.count,
                     primary.interfaceName ?: @"none",
                     primary.ssid ?: @"<none>"]];
    [self appendLog:[NSString stringWithFormat:@"[INFO] startMonitoringEvent=%@ domain=%@ code=%ld",
                     started ? @"YES" : @"NO", monErr.domain ?: @"none", (long)monErr.code]];
    BOOL ok = (client != nil && names != nil && (started || (monErr != nil && [monErr.domain isEqualToString:CWErrorDomain] && monErr.code == kCWNotSupportedErr)));
    [self appendLog:ok ? @"[PASS] CoreWLAN client checks passed." : @"[FAIL] CoreWLAN check failed."];
    return ok;
}

- (BOOL)testCoreBluetooth
{
    [self appendLog:@"--- CoreBluetooth (Relocated Framework Shim) ---"];
    CBUUID *heartRate = [CBUUID UUIDWithString:@"180D"];
    Class centralCls = [CBCentralManager class];
    BOOL ok = (heartRate != nil && centralCls != Nil);
    NSString *uuidDesc = [heartRate respondsToSelector:@selector(UUIDString)]
        ? heartRate.UUIDString
        : heartRate.description;
    [self appendLog:[NSString stringWithFormat:@"[INFO] CBUUID(180D)=%@ CBCentralManager=%@",
                     uuidDesc,
                     NSStringFromClass(centralCls)]];
    [self appendLog:ok ? @"[PASS] CoreBluetooth shim checks passed." : @"[FAIL] CoreBluetooth check failed."];
    return ok;
}

- (BOOL)testCoreImage
{
    [self appendLog:@"--- CoreImage ---"];
    BOOL ok = ([CIQRCodeFeature class] != Nil &&
               [CIRectangleFeature class] != Nil &&
               CIDetectorTypeQRCode != nil &&
               CIDetectorTypeRectangle != nil &&
               kCIInputLuminanceNoiseReductionAmountKey != nil);
    [self appendLog:[NSString stringWithFormat:@"[INFO] QR=%@ Rect=%@ NRKey=%@",
                     CIDetectorTypeQRCode, CIDetectorTypeRectangle, kCIInputLuminanceNoiseReductionAmountKey]];
    [self appendLog:ok ? @"[PASS] CoreImage feature & constant checks passed." : @"[FAIL] CoreImage check failed."];
    return ok;
}

- (BOOL)testCoreServicesTextSecurity
{
    [self appendLog:@"--- CoreServices / CoreText / Security ---"];
    BOOL utOk = (kUTTypeJSON != NULL && !UTTypeIsDynamic(kUTTypeJSON) && UTTypeIsDynamic(CFSTR("dyn.yosemite")));
    CFURLRef fileURL = CFURLCreateWithFileSystemPath(kCFAllocatorDefault, CFSTR("/tmp/test.txt"), kCFURLPOSIXPathStyle, false);
    CFErrorRef lsErr = NULL;
    CFURLRef appURL = LSCopyDefaultApplicationURLForURL(fileURL, kLSRolesViewer, &lsErr);
    NSString *appPath = appURL ? [(__bridge NSURL *)appURL path] : @"<none>";
    if (appURL) CFRelease(appURL);
    if (lsErr) CFRelease(lsErr);
    if (fileURL) CFRelease(fileURL);

    CFStringRef rubyText[kCTRubyPositionCount] = { CFSTR("yo"), NULL, NULL, NULL };
    CTRubyAnnotationRef ruby = CTRubyAnnotationCreate(kCTRubyAlignmentCenter, kCTRubyOverhangAuto, 0.5, rubyText);
    BOOL rubyOk = (ruby != NULL &&
                   CTRubyAnnotationGetAlignment(ruby) == kCTRubyAlignmentCenter &&
                   CFStringCompare(CTRubyAnnotationGetTextForPosition(ruby, kCTRubyPositionBefore), CFSTR("yo"), 0) == kCFCompareEqualTo);
    if (ruby) CFRelease(ruby);

    CFErrorRef secErr = NULL;
    SecAccessControlRef ac = SecAccessControlCreateWithFlags(kCFAllocatorDefault,
                                                             kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                                                             kSecAccessControlUserPresence,
                                                             &secErr);
    BOOL secOk = (ac != NULL);
    if (ac) CFRelease(ac);
    if (secErr) CFRelease(secErr);

    [self appendLog:[NSString stringWithFormat:@"[INFO] kUTTypeJSON=%@ defaultApp=%@ ruby=%@ secAC=%@",
                     (__bridge NSString *)kUTTypeJSON, appPath, rubyOk ? @"OK" : @"FAIL", secOk ? @"OK" : @"FAIL"]];
    BOOL ok = (utOk && rubyOk && secOk);
    [self appendLog:ok ? @"[PASS] CoreServices / CoreText / Security checks passed." : @"[FAIL] CoreServices / CoreText / Security check failed."];
    return ok;
}

- (BOOL)runAllTestsWithReset:(BOOL)reset
{
    if (reset) {
        [self clearLog];
    }
    [self appendLog:@"=== Running All Shimmed Framework Tests ==="];
    NSArray *results = @[
        @([self testFoundationAndSystem]),
        @([self testNotificationCenter]),
        @([self testWebKit]),
        @([self testLocalAuth]),
        @([self testCoreData]),
        @([self testAVFoundation]),
        @([self testCoreLocation]),
        @([self testCoreWLAN]),
        @([self testCoreBluetooth]),
        @([self testCoreImage]),
        @([self testCoreServicesTextSecurity]),
    ];
    NSUInteger passed = 0;
    for (NSNumber *r in results) {
        if (r.boolValue) passed++;
    }
    NSUInteger total = results.count;
    NSString *summary = [NSString stringWithFormat:@"Summary: %lu/%lu framework suites passed.",
                         (unsigned long)passed, (unsigned long)total];
    [self appendLog:summary];
    if (self.summaryLabel != nil) {
        self.summaryLabel.stringValue = summary;
    }
    return (passed == total);
}

- (void)actionRunAll:(__unused id)sender { [self runAllTestsWithReset:YES]; }
- (void)actionFoundation:(__unused id)sender { [self testFoundationAndSystem]; }
- (void)actionNC:(__unused id)sender { [self testNotificationCenter]; }
- (void)actionWebKit:(__unused id)sender { [self testWebKit]; }
- (void)actionLocalAuth:(__unused id)sender { [self testLocalAuth]; }
- (void)actionCoreData:(__unused id)sender { [self testCoreData]; }
- (void)actionAVF:(__unused id)sender { [self testAVFoundation]; }
- (void)actionCoreLocation:(__unused id)sender { [self testCoreLocation]; }
- (void)actionCoreWLAN:(__unused id)sender { [self testCoreWLAN]; }
- (void)actionCoreBluetooth:(__unused id)sender { [self testCoreBluetooth]; }
- (void)actionCoreImage:(__unused id)sender { [self testCoreImage]; }
- (void)actionCoreServices:(__unused id)sender { [self testCoreServicesTextSecurity]; }
- (void)actionClearLog:(__unused id)sender { [self clearLog]; }

- (void)actionPreviewLegacyWebView:(__unused id)sender
{
    YNLegacyWebPreviewViewController *vc = [[YNLegacyWebPreviewViewController alloc] init];
    vc.htmlString =
        @"<html><body style='font-family:-apple-system,Helvetica Neue,sans-serif;padding:18px;background:#f7f8fa;color:#222'>"
         "<h2 style='margin-top:0'>WebKit Compatibility Report</h2>"
         "<p>This sheet is rendered using legacy <b>WebView</b> (WebKit1), which ships natively in OS X 10.9 Mavericks.</p>"
         "<p><b>WKWebView (WebKit2)</b> relies on OS X 10.10 out-of-process XPC services "
         "(<code>com.apple.WebKit.WebContent</code> &amp; <code>Networking</code>) and is intentionally not shimmed.</p>"
         "<ul><li><b>NotificationCenter</b>: Link-safe shims loaded</li>"
         "<li><b>LocalAuthentication</b>: Honest Touch ID unavailable status</li>"
         "<li><b>CoreData</b>: Batch updates &amp; async fetches emulated</li>"
         "<li><b>CoreBluetooth</b>: Pure re-export shim</li></ul>"
         "</body></html>";
    [self presentViewControllerAsSheet:vc];
}

@end

/* ========================================================================
 * Tab 3: SceneKitDemoViewController
 * ======================================================================== */

@interface SceneKitDemoViewController : NSViewController
@property (nonatomic, strong) SCNView *scnView;
@property (nonatomic, strong) SCNNode *boxNode;
@property (nonatomic, strong) SCNNode *orbitNode;
@property (nonatomic, strong) NSTextField *statusLabel;
- (BOOL)verifySceneKitMatrixAndEnumeration;
@end

@implementation SceneKitDemoViewController

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        self.title = @"SceneKit 3D";
    }
    return self;
}

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 700, 560)];
    container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.view = container;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    NSView *v = self.view;
    CGFloat w = NSWidth(v.bounds);
    CGFloat h = NSHeight(v.bounds);

    self.scnView = [[SCNView alloc] initWithFrame:NSMakeRect(16, 62, w - 32, h - 102)];
    self.scnView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.scnView.allowsCameraControl = YES;
    self.scnView.autoenablesDefaultLighting = YES;
    self.scnView.backgroundColor = [NSColor colorWithCalibratedWhite:0.12 alpha:1.0];

    SCNScene *scene = [SCNScene scene];
    SCNNode *cameraNode = [SCNNode node];
    cameraNode.camera = [SCNCamera camera];
    cameraNode.position = SCNVector3Make(0, 1.5, 6.0);
    [scene.rootNode addChildNode:cameraNode];

    SCNBox *box = [SCNBox boxWithWidth:1.8 height:1.8 length:1.8 chamferRadius:0.18];
    box.firstMaterial.diffuse.contents = [NSColor colorWithCalibratedRed:0.20 green:0.55 blue:0.95 alpha:1.0];
    self.boxNode = [SCNNode nodeWithGeometry:box];
    self.boxNode.name = @"HeroBox";
    [scene.rootNode addChildNode:self.boxNode];

    SCNSphere *sphere = [SCNSphere sphereWithRadius:0.45];
    sphere.firstMaterial.diffuse.contents = [NSColor colorWithCalibratedRed:0.95 green:0.65 blue:0.15 alpha:1.0];
    self.orbitNode = [SCNNode nodeWithGeometry:sphere];
    self.orbitNode.name = @"OrbitSphere";
    self.orbitNode.position = SCNVector3Make(2.0, 0.4, 0.0);
    [self.boxNode addChildNode:self.orbitNode];

    self.scnView.scene = scene;
    [v addSubview:self.scnView];

    self.statusLabel = YNMakeLabel(@"Drag to orbit camera. Use buttons to test shimmed 10.10 SCNAction & SCNMatrix4 APIs.",
                                   NSMakeRect(16, h - 32, w - 32, 20),
                                   [NSFont systemFontOfSize:12.0],
                                   [NSColor secondaryLabelColor]);
    self.statusLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:self.statusLabel];

    NSArray *buttons = @[
        @[ @"Rotate",        @"actionRotate:",   @(78.0) ],
        @[ @"Scale Pulse",   @"actionScale:",    @(96.0) ],
        @[ @"Move",          @"actionMove:",     @(72.0) ],
        @[ @"Fade",          @"actionFade:",     @(72.0) ],
        @[ @"Sequence",      @"actionSequence:", @(88.0) ],
        @[ @"Matrix/Enum",   @"actionCheck:",    @(108.0) ],
        @[ @"Reset",         @"actionReset:",    @(74.0) ],
    ];
    CGFloat x = 16.0;
    for (NSArray *spec in buttons) {
        CGFloat bw = (CGFloat)[spec[2] doubleValue];
        NSButton *btn = YNMakeButton(spec[0], NSMakeRect(x, 18, bw, 28), self, NSSelectorFromString(spec[1]));
        btn.autoresizingMask = NSViewMaxXMargin | NSViewMaxYMargin;
        [v addSubview:btn];
        x += bw + 6.0;
    }
}

- (BOOL)verifySceneKitMatrixAndEnumeration
{
    SCNNode *root = self.scnView.scene.rootNode;
    __block NSUInteger count = 0;
    [root enumerateChildNodesUsingBlock:^(__unused SCNNode *child, __unused BOOL *stop) {
        count++;
    }];
    SCNMatrix4 t = SCNMatrix4MakeTranslation(3.0, -2.0, 5.0);
    SCNMatrix4 inv = SCNMatrix4Invert(t);
    SCNMatrix4 prod = SCNMatrix4Mult(t, inv);
    BOOL isId = SCNMatrix4IsIdentity(prod) && SCNMatrix4IsIdentity(SCNMatrix4Identity);
    BOOL ok = (count >= 2 && isId);
    if (self.statusLabel != nil) {
        self.statusLabel.stringValue = [NSString stringWithFormat:@"Enumerated %lu child nodes | T*inv(T) isIdentity=%@ | %@",
                                        (unsigned long)count, isId ? @"YES" : @"NO", ok ? @"PASS" : @"FAIL"];
    }
    return ok;
}

- (void)actionRotate:(__unused id)sender
{
    SCNAction *rot = [SCNAction rotateByX:0.4 y:1.2 z:0.0 duration:0.6];
    [self.boxNode runAction:rot forKey:@"rotate"];
    self.statusLabel.stringValue = @"Running SCNAction rotateByX:y:z:duration:";
}

- (void)actionScale:(__unused id)sender
{
    SCNAction *seq = [SCNAction sequence:@[
        [SCNAction scaleTo:1.3 duration:0.25],
        [SCNAction scaleTo:1.0 duration:0.25],
    ]];
    [self.boxNode runAction:seq forKey:@"scale"];
    self.statusLabel.stringValue = @"Running SCNAction scaleTo sequence";
}

- (void)actionMove:(__unused id)sender
{
    SCNAction *seq = [SCNAction sequence:@[
        [SCNAction moveByX:0.8 y:0.4 z:0.0 duration:0.3],
        [SCNAction moveByX:-0.8 y:-0.4 z:0.0 duration:0.3],
    ]];
    [self.boxNode runAction:seq forKey:@"move"];
    self.statusLabel.stringValue = @"Running SCNAction moveByX:y:z:duration:";
}

- (void)actionFade:(__unused id)sender
{
    SCNAction *seq = [SCNAction sequence:@[
        [SCNAction fadeOpacityTo:0.3 duration:0.3],
        [SCNAction fadeOpacityTo:1.0 duration:0.3],
    ]];
    [self.boxNode runAction:seq forKey:@"fade"];
    self.statusLabel.stringValue = @"Running SCNAction fadeOpacityTo:duration:";
}

- (void)actionSequence:(__unused id)sender
{
    __weak typeof(self) weakSelf = self;
    SCNAction *seq = [SCNAction sequence:@[
        [SCNAction rotateByX:0.0 y:M_PI_2 z:0.0 duration:0.4],
        [SCNAction waitForDuration:0.1],
        [SCNAction runBlock:^(__unused SCNNode *node) {
            dispatch_async(dispatch_get_main_queue(), ^{
                weakSelf.statusLabel.stringValue = @"SCNAction sequence runBlock completed.";
            });
        }],
    ]];
    [self.boxNode runAction:seq forKey:@"combo" completionHandler:^{
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.statusLabel.stringValue = @"SCNAction sequence completionHandler fired.";
        });
    }];
}

- (void)actionCheck:(__unused id)sender
{
    [self verifySceneKitMatrixAndEnumeration];
}

- (void)actionReset:(__unused id)sender
{
    [self.boxNode removeAllActions];
    self.boxNode.transform = SCNMatrix4Identity;
    self.boxNode.position = SCNVector3Zero;
    self.boxNode.scale = SCNVector3Make(1.0, 1.0, 1.0);
    self.boxNode.opacity = 1.0;
    self.statusLabel.stringValue = @"Reset node transform to SCNMatrix4Identity.";
}

@end

/* ========================================================================
 * Tab 4: SpriteKitDemoViewController
 * ======================================================================== */

@interface SpriteKitDemoViewController : NSViewController
@property (nonatomic, strong) SKView *skView;
@property (nonatomic, strong) SKScene *scene;
@property (nonatomic, strong) NSTextField *statusLabel;
@property (nonatomic, assign) NSUInteger spawnCounter;
- (BOOL)verifySpriteKitShapesAndSubscript;
@end

@implementation SpriteKitDemoViewController

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        self.title = @"SpriteKit 2D";
    }
    return self;
}

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 700, 560)];
    container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.view = container;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    NSView *v = self.view;
    CGFloat w = NSWidth(v.bounds);
    CGFloat h = NSHeight(v.bounds);

    self.statusLabel = YNMakeLabel(@"Shimmed 10.10 SKShapeNode factory methods & SKNode keyed subscripting.",
                                   NSMakeRect(16, h - 32, w - 32, 20),
                                   [NSFont systemFontOfSize:12.0],
                                   [NSColor secondaryLabelColor]);
    self.statusLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:self.statusLabel];

    self.skView = [[SKView alloc] initWithFrame:NSMakeRect(16, 62, w - 32, h - 102)];
    self.skView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.scene = [SKScene sceneWithSize:CGSizeMake(640, 420)];
    self.scene.scaleMode = SKSceneScaleModeResizeFill;
    self.scene.backgroundColor = [NSColor colorWithCalibratedRed:0.10 green:0.12 blue:0.18 alpha:1.0];
    [self seedInitialShapes];
    [self.skView presentScene:self.scene];
    [v addSubview:self.skView];

    NSArray *buttons = @[
        @[ @"Spawn Circle",   @"actionSpawnCircle:",   @(108.0) ],
        @[ @"Spawn Rect",     @"actionSpawnRect:",     @(100.0) ],
        @[ @"Spawn Triangle", @"actionSpawnTriangle:", @(122.0) ],
        @[ @"Spin All",       @"actionSpinAll:",       @(84.0) ],
        @[ @"Test Subscript", @"actionTestSubscript:", @(116.0) ],
        @[ @"Reset",          @"actionReset:",         @(76.0) ],
    ];
    CGFloat x = 16.0;
    for (NSArray *spec in buttons) {
        CGFloat bw = (CGFloat)[spec[2] doubleValue];
        NSButton *btn = YNMakeButton(spec[0], NSMakeRect(x, 18, bw, 28), self, NSSelectorFromString(spec[1]));
        btn.autoresizingMask = NSViewMaxXMargin | NSViewMaxYMargin;
        [v addSubview:btn];
        x += bw + 6.0;
    }
}

- (void)addShapeNode:(SKShapeNode *)node color:(NSColor *)color atPoint:(CGPoint)pt
{
    self.spawnCounter++;
    node.name = [NSString stringWithFormat:@"shape_%lu", (unsigned long)self.spawnCounter];
    node.fillColor = color;
    node.strokeColor = [NSColor whiteColor];
    node.lineWidth = 2.0;
    node.position = pt;
    [self.scene addChild:node];
    self.statusLabel.stringValue = [NSString stringWithFormat:@"Shapes in scene: %lu (last: %@)",
                                    (unsigned long)self.scene.children.count, node.name];
}

- (void)seedInitialShapes
{
    [self.scene removeAllChildren];
    self.spawnCounter = 0;
    [self addShapeNode:[SKShapeNode shapeNodeWithCircleOfRadius:34.0]
                 color:[NSColor colorWithCalibratedRed:0.25 green:0.65 blue:0.95 alpha:0.9]
               atPoint:CGPointMake(140, 220)];
    [self addShapeNode:[SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(78, 56) cornerRadius:12.0]
                 color:[NSColor colorWithCalibratedRed:0.95 green:0.55 blue:0.20 alpha:0.9]
               atPoint:CGPointMake(280, 220)];
    [self addShapeNode:[SKShapeNode shapeNodeWithEllipseOfSize:CGSizeMake(90, 50)]
                 color:[NSColor colorWithCalibratedRed:0.35 green:0.85 blue:0.45 alpha:0.9]
               atPoint:CGPointMake(430, 220)];
    CGPoint pts[4] = { CGPointMake(0, 38), CGPointMake(34, -26), CGPointMake(-34, -26), CGPointMake(0, 38) };
    [self addShapeNode:[SKShapeNode shapeNodeWithPoints:pts count:4]
                 color:[NSColor colorWithCalibratedRed:0.85 green:0.35 blue:0.75 alpha:0.9]
               atPoint:CGPointMake(560, 220)];
}

- (CGPoint)randomPoint
{
    CGFloat x = 60.0 + (CGFloat)(arc4random_uniform(500));
    CGFloat y = 60.0 + (CGFloat)(arc4random_uniform(300));
    return CGPointMake(x, y);
}

- (BOOL)verifySpriteKitShapesAndSubscript
{
    NSArray *matches = self.scene[@"shape_.*"];
    BOOL ok = (matches.count == self.scene.children.count && matches.count >= 4);
    if (self.statusLabel != nil) {
        self.statusLabel.stringValue = [NSString stringWithFormat:@"Subscript scene[@\"shape_.*\"] matched %lu nodes | %@",
                                        (unsigned long)matches.count, ok ? @"PASS" : @"FAIL"];
    }
    return ok;
}

- (void)actionSpawnCircle:(__unused id)sender
{
    [self addShapeNode:[SKShapeNode shapeNodeWithCircleOfRadius:24.0]
                 color:[NSColor colorWithCalibratedRed:0.2 green:0.7 blue:1.0 alpha:0.85]
               atPoint:[self randomPoint]];
}

- (void)actionSpawnRect:(__unused id)sender
{
    [self addShapeNode:[SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(56, 40) cornerRadius:8.0]
                 color:[NSColor colorWithCalibratedRed:1.0 green:0.6 blue:0.2 alpha:0.85]
               atPoint:[self randomPoint]];
}

- (void)actionSpawnTriangle:(__unused id)sender
{
    CGPoint pts[4] = { CGPointMake(0, 28), CGPointMake(26, -20), CGPointMake(-26, -20), CGPointMake(0, 28) };
    [self addShapeNode:[SKShapeNode shapeNodeWithPoints:pts count:4]
                 color:[NSColor colorWithCalibratedRed:0.9 green:0.3 blue:0.6 alpha:0.85]
               atPoint:[self randomPoint]];
}

- (void)actionSpinAll:(__unused id)sender
{
    SKAction *spin = [SKAction repeatActionForever:[SKAction rotateByAngle:(CGFloat)M_PI duration:2.0]];
    for (SKNode *child in self.scene.children) {
        [child runAction:spin];
    }
    self.statusLabel.stringValue = @"Spinning all shapes with SKAction.";
}

- (void)actionTestSubscript:(__unused id)sender
{
    [self verifySpriteKitShapesAndSubscript];
}

- (void)actionReset:(__unused id)sender
{
    [self seedInitialShapes];
}

@end

/* ========================================================================
 * Tab 5: AppKitLabViewController
 * ======================================================================== */

@interface YNGestureCanvasView : NSView
@property (nonatomic, assign) NSPoint boxCenter;
@property (nonatomic, assign) CGFloat boxScale;
@property (nonatomic, assign) CGFloat boxRotationDeg;
@end

@implementation YNGestureCanvasView

- (instancetype)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self != nil) {
        _boxCenter = NSMakePoint(NSMidX(self.bounds), NSMidY(self.bounds));
        _boxScale = 1.0;
        _boxRotationDeg = 0.0;
    }
    return self;
}

- (void)drawRect:(NSRect)dirtyRect
{
    [[NSColor colorWithCalibratedWhite:0.96 alpha:1.0] setFill];
    NSRectFill(dirtyRect);

    [[NSColor colorWithCalibratedWhite:0.80 alpha:1.0] setStroke];
    NSBezierPath *border = [NSBezierPath bezierPathWithRect:NSInsetRect(self.bounds, 0.5, 0.5)];
    [border stroke];

    NSGraphicsContext *ctx = [NSGraphicsContext currentContext];
    [ctx saveGraphicsState];
    NSAffineTransform *xf = [NSAffineTransform transform];
    [xf translateXBy:self.boxCenter.x yBy:self.boxCenter.y];
    [xf rotateByDegrees:self.boxRotationDeg];
    [xf scaleBy:self.boxScale];
    [xf concat];

    NSRect boxRect = NSMakeRect(-45, -30, 90, 60);
    [[NSColor colorWithCalibratedRed:0.20 green:0.52 blue:0.95 alpha:0.85] setFill];
    NSBezierPath *box = [NSBezierPath bezierPathWithRoundedRect:boxRect xRadius:8 yRadius:8];
    [box fill];
    [[NSColor whiteColor] setStroke];
    [box stroke];

    [@"Gesture" drawAtPoint:NSMakePoint(-24, -8)
             withAttributes:@{ NSForegroundColorAttributeName : [NSColor whiteColor],
                               NSFontAttributeName : [NSFont boldSystemFontOfSize:13.0] }];
    [ctx restoreGraphicsState];
}

@end

@interface AppKitLabViewController : NSViewController
@property (nonatomic, strong) YNGestureCanvasView *canvasView;
@property (nonatomic, strong) NSTextField *telemetryLabel;
@property (nonatomic, assign) NSPoint panStartCenter;
@property (nonatomic, weak) NSStatusItem *statusItemRef;
@end

@implementation AppKitLabViewController

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        self.title = @"AppKit & Gestures";
    }
    return self;
}

- (void)loadView
{
    NSView *container = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 700, 560)];
    container.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.view = container;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    NSView *v = self.view;
    CGFloat w = NSWidth(v.bounds);
    CGFloat h = NSHeight(v.bounds);

    NSTextField *hdr = YNMakeLabel(@"Gesture Recognizers (Click / Press / Pan / Magnify / Rotate)",
                                   NSMakeRect(16, h - 34, w - 32, 20),
                                   [NSFont boldSystemFontOfSize:13.0],
                                   [NSColor labelColor]);
    hdr.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:hdr];

    self.canvasView = [[YNGestureCanvasView alloc] initWithFrame:NSMakeRect(16, h - 224, w - 32, 184)];
    self.canvasView.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [self.canvasView addGestureRecognizer:[[NSClickGestureRecognizer alloc] initWithTarget:self action:@selector(handleClick:)]];
    [self.canvasView addGestureRecognizer:[[NSPressGestureRecognizer alloc] initWithTarget:self action:@selector(handlePress:)]];
    [self.canvasView addGestureRecognizer:[[NSPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)]];
    [self.canvasView addGestureRecognizer:[[NSMagnificationGestureRecognizer alloc] initWithTarget:self action:@selector(handleMagnify:)]];
    [self.canvasView addGestureRecognizer:[[NSRotationGestureRecognizer alloc] initWithTarget:self action:@selector(handleRotate:)]];
    [v addSubview:self.canvasView];

    self.telemetryLabel = YNMakeLabel(@"Interact with the canvas above to see gesture telemetry.",
                                      NSMakeRect(16, h - 248, w - 32, 18),
                                      [NSFont userFixedPitchFontOfSize:11.0],
                                      [NSColor secondaryLabelColor]);
    self.telemetryLabel.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:self.telemetryLabel];

    /* Vibrant material swatches */
    NSTextField *vevHdr = YNMakeLabel(@"NSVisualEffectView Materials",
                                      NSMakeRect(16, h - 278, 300, 18),
                                      [NSFont boldSystemFontOfSize:12.5],
                                      [NSColor labelColor]);
    vevHdr.autoresizingMask = NSViewMaxXMargin | NSViewMinYMargin;
    [v addSubview:vevHdr];

    NSArray *materials = @[
        @[ @"Dark",     @(NSVisualEffectMaterialDark),     [NSColor whiteColor] ],
        @[ @"Light",    @(NSVisualEffectMaterialLight),    [NSColor labelColor] ],
        @[ @"Titlebar", @(NSVisualEffectMaterialTitlebar), [NSColor labelColor] ],
    ];
    CGFloat sx = 16.0;
    for (NSArray *spec in materials) {
        NSVisualEffectView *card = [[NSVisualEffectView alloc] initWithFrame:NSMakeRect(sx, h - 344, 150, 60)];
        card.material = (NSVisualEffectMaterial)[spec[1] integerValue];
        card.blendingMode = NSVisualEffectBlendingModeBehindWindow;
        card.state = NSVisualEffectStateActive;
        card.autoresizingMask = NSViewMaxXMargin | NSViewMinYMargin;
        NSTextField *lbl = YNMakeLabel(spec[0], NSMakeRect(12, 20, 126, 20), [NSFont boldSystemFontOfSize:13.0], spec[2]);
        [card addSubview:lbl];
        [v addSubview:card];
        sx += 160.0;
    }

    /* Label colors & weighted NSFontDescriptor */
    NSTextField *c1 = YNMakeLabel(@"labelColor (Regular)", NSMakeRect(16, h - 376, 260, 20), [self fontWithWeight:0.0 size:13.0], [NSColor labelColor]);
    NSTextField *c2 = YNMakeLabel(@"secondaryLabelColor (Medium)", NSMakeRect(16, h - 398, 260, 20), [self fontWithWeight:0.23 size:13.0], [NSColor secondaryLabelColor]);
    NSTextField *c3 = YNMakeLabel(@"tertiaryLabelColor (Bold)", NSMakeRect(16, h - 420, 260, 20), [self fontWithWeight:0.4 size:13.0], [NSColor tertiaryLabelColor]);
    NSTextField *c4 = YNMakeLabel(@"quaternaryLabelColor (Light)", NSMakeRect(16, h - 442, 260, 20), [self fontWithWeight:-0.4 size:13.0], [NSColor quaternaryLabelColor]);
    for (NSTextField *tf in @[ c1, c2, c3, c4 ]) {
        tf.autoresizingMask = NSViewMaxXMargin | NSViewMinYMargin;
        [v addSubview:tf];
    }

    /* Action buttons for AppKit 10.10 features */
    NSArray *btns = @[
        @[ @"Test AX Element",     @"actionTestAX:",       @(128.0) ],
        @[ @"Toggle Status Dim",   @"actionToggleStatus:", @(142.0) ],
        @[ @"Present Sheet",       @"actionSheet:",        @(112.0) ],
        @[ @"Present Popover",     @"actionPopover:",      @(126.0) ],
        @[ @"Present Modal Win",   @"actionModal:",        @(144.0) ],
    ];
    CGFloat bx = 16.0;
    for (NSArray *spec in btns) {
        CGFloat bw = (CGFloat)[spec[2] doubleValue];
        NSButton *btn = YNMakeButton(spec[0], NSMakeRect(bx, 20, bw, 28), self, NSSelectorFromString(spec[1]));
        btn.autoresizingMask = NSViewMaxXMargin | NSViewMaxYMargin;
        [v addSubview:btn];
        bx += bw + 6.0;
    }
}

- (NSFont *)fontWithWeight:(CGFloat)weight size:(CGFloat)size
{
    NSFont *base = [NSFont systemFontOfSize:size];
    NSFontDescriptor *desc = [base.fontDescriptor fontDescriptorByAddingAttributes:@{
        NSFontTraitsAttribute : @{ NSFontWeightTrait : @(weight) }
    }];
    return [NSFont fontWithDescriptor:desc size:size] ?: base;
}

- (void)handleClick:(NSClickGestureRecognizer *)sender
{
    NSPoint pt = [sender locationInView:self.canvasView];
    self.canvasView.boxCenter = pt;
    [self.canvasView setNeedsDisplay:YES];
    self.telemetryLabel.stringValue = [NSString stringWithFormat:@"Click at (%.0f, %.0f)", pt.x, pt.y];
}

- (void)handlePress:(NSPressGestureRecognizer *)sender
{
    NSPoint pt = [sender locationInView:self.canvasView];
    self.telemetryLabel.stringValue = [NSString stringWithFormat:@"Press state=%ld at (%.0f, %.0f)", (long)sender.state, pt.x, pt.y];
}

- (void)handlePan:(NSPanGestureRecognizer *)sender
{
    NSPoint t = [sender translationInView:self.canvasView];
    if (sender.state == NSGestureRecognizerStateBegan) {
        self.panStartCenter = self.canvasView.boxCenter;
    }
    self.canvasView.boxCenter = NSMakePoint(self.panStartCenter.x + t.x, self.panStartCenter.y + t.y);
    [self.canvasView setNeedsDisplay:YES];
    self.telemetryLabel.stringValue = [NSString stringWithFormat:@"Pan state=%ld translation=(%.0f, %.0f)", (long)sender.state, t.x, t.y];
}

- (void)handleMagnify:(NSMagnificationGestureRecognizer *)sender
{
    self.canvasView.boxScale = MAX(0.4, MIN(2.5, 1.0 + sender.magnification));
    [self.canvasView setNeedsDisplay:YES];
    self.telemetryLabel.stringValue = [NSString stringWithFormat:@"Magnify scale=%.2f", self.canvasView.boxScale];
}

- (void)handleRotate:(NSRotationGestureRecognizer *)sender
{
    self.canvasView.boxRotationDeg = sender.rotationInDegrees;
    [self.canvasView setNeedsDisplay:YES];
    self.telemetryLabel.stringValue = [NSString stringWithFormat:@"Rotate degrees=%.1f", sender.rotationInDegrees];
}

- (void)actionTestAX:(__unused id)sender
{
    NSAccessibilityElement *elem = [NSAccessibilityElement accessibilityElementWithRole:NSAccessibilityButtonRole
                                                                                  frame:NSMakeRect(0, 0, 24, 24)
                                                                                  label:@"Demo Button"
                                                                                 parent:self.canvasView];
    self.telemetryLabel.stringValue = [NSString stringWithFormat:@"NSAccessibilityElement created: role=%@ label=%@",
                                       elem.accessibilityRole, elem.accessibilityLabel];
}

- (void)actionToggleStatus:(__unused id)sender
{
    if (self.statusItemRef.button != nil) {
        BOOL next = !self.statusItemRef.button.appearsDisabled;
        self.statusItemRef.button.appearsDisabled = next;
        self.telemetryLabel.stringValue = [NSString stringWithFormat:@"NSStatusBarButton.appearsDisabled = %@", next ? @"YES" : @"NO"];
    } else {
        self.telemetryLabel.stringValue = @"No status item attached.";
    }
}

- (void)actionSheet:(__unused id)sender
{
    YNInfoPanelViewController *vc = [[YNInfoPanelViewController alloc] init];
    vc.preferredContentSize = NSMakeSize(380, 170);
    vc.heading = @"Presented Sheet";
    vc.showsDismissButton = YES;
    vc.detailText = @"This sheet was presented via OS X 10.10 -[NSViewController presentViewControllerAsSheet:].";
    [self presentViewControllerAsSheet:vc];
}

- (void)actionPopover:(id)sender
{
    NSView *anchor = [sender isKindOfClass:[NSView class]] ? (NSView *)sender : self.view;
    YNInfoPanelViewController *vc = [[YNInfoPanelViewController alloc] init];
    vc.preferredContentSize = NSMakeSize(320, 130);
    vc.heading = @"Presented Popover";
    vc.showsDismissButton = NO;
    vc.detailText = @"Transient popover via -[NSViewController presentViewController:asPopoverRelativeToRect:ofView:preferredEdge:behavior:].";
    [self presentViewController:vc
        asPopoverRelativeToRect:anchor.bounds
                         ofView:anchor
                  preferredEdge:NSMaxYEdge
                       behavior:NSPopoverBehaviorTransient];
}

- (void)actionModal:(__unused id)sender
{
    YNInfoPanelViewController *vc = [[YNInfoPanelViewController alloc] init];
    vc.preferredContentSize = NSMakeSize(380, 170);
    vc.heading = @"Modal Window";
    vc.showsDismissButton = YES;
    vc.detailText = @"Presented via -[NSViewController presentViewControllerAsModalWindow:].";
    [self presentViewControllerAsModalWindow:vc];
}

@end

/* ========================================================================
 * SidebarViewController
 * ======================================================================== */

@class SidebarViewController;
@protocol YNSidebarDelegate <NSObject>
- (void)sidebar:(SidebarViewController *)sidebar didSelectNote:(YNNoteItem *)note;
- (void)sidebarDidRequestNewNote:(SidebarViewController *)sidebar;
- (void)sidebarDidRequestDeleteNote:(SidebarViewController *)sidebar;
@end

@interface SidebarViewController : NSViewController <NSTableViewDataSource, NSTableViewDelegate, NSTextFieldDelegate>
@property (nonatomic, weak) id<YNSidebarDelegate> sidebarDelegate;
@property (nonatomic, assign) NSInteger clickCount;
@property (nonatomic, strong) NSVisualEffectView *vibrancyView;
@property (nonatomic, strong) NSSegmentedControl *materialControl;
@property (nonatomic, strong) NSTextField *searchField;
@property (nonatomic, strong) NSTableView *tableView;
@property (nonatomic, strong) NSTextField *clickLabel;
@property (nonatomic, strong) NSArray *allNotes;
@property (nonatomic, strong) NSMutableArray *filteredNotes;
- (void)handleClick:(NSClickGestureRecognizer *)sender;
- (void)reloadNotes:(NSArray *)notes selectingNote:(YNNoteItem *)note;
- (YNNoteItem *)selectedNote;
- (void)cycleVibrancyMaterial;
@end

@implementation SidebarViewController

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        self.allNotes = @[];
        self.filteredNotes = [NSMutableArray array];
    }
    return self;
}

- (void)loadView
{
    NSVisualEffectView *vev = [[NSVisualEffectView alloc] initWithFrame:NSMakeRect(0, 0, 246, 560)];
    vev.autoresizingMask = NSViewHeightSizable;
    vev.material = NSVisualEffectMaterialDark;
    vev.blendingMode = NSVisualEffectBlendingModeBehindWindow;
    vev.state = NSVisualEffectStateFollowsWindowActiveState;
    self.vibrancyView = vev;
    self.view = vev;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    NSView *v = self.view;
    CGFloat w = NSWidth(v.bounds);
    CGFloat h = NSHeight(v.bounds);

    NSTextField *hdr = YNMakeLabel(@"NOTES",
                                   NSMakeRect(12, h - 52, 68, 18),
                                   [NSFont boldSystemFontOfSize:11.0],
                                   [NSColor whiteColor]);
    hdr.autoresizingMask = NSViewMaxXMargin | NSViewMinYMargin;
    [v addSubview:hdr];

    self.materialControl = [[NSSegmentedControl alloc] initWithFrame:NSMakeRect(w - 130, h - 56, 118, 22)];
    self.materialControl.segmentCount = 2;
    [self.materialControl setLabel:@"Dark" forSegment:0];
    [self.materialControl setLabel:@"Light" forSegment:1];
    [self.materialControl setWidth:55.0 forSegment:0];
    [self.materialControl setWidth:55.0 forSegment:1];
    self.materialControl.selectedSegment = 0;
    self.materialControl.target = self;
    self.materialControl.action = @selector(materialChanged:);
    self.materialControl.autoresizingMask = NSViewMinXMargin | NSViewMinYMargin;
    [v addSubview:self.materialControl];

    self.searchField = [[NSTextField alloc] initWithFrame:NSMakeRect(12, h - 86, w - 24, 24)];
    self.searchField.placeholderString = @"Search notes...";
    self.searchField.delegate = self;
    self.searchField.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    [v addSubview:self.searchField];

    NSScrollView *scroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(12, 84, w - 24, h - 180)];
    scroll.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    scroll.hasVerticalScroller = YES;
    scroll.borderType = NSBezelBorder;

    self.tableView = [[NSTableView alloc] initWithFrame:scroll.bounds];
    NSTableColumn *col = [[NSTableColumn alloc] initWithIdentifier:@"title"];
    col.width = w - 44;
    col.title = @"Notes";
    [self.tableView addTableColumn:col];
    self.tableView.headerView = nil;
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    scroll.documentView = self.tableView;
    [v addSubview:scroll];

    NSButton *newBtn = YNMakeButton(@"+ New", NSMakeRect(12, 48, (w - 30) * 0.5, 26), self, @selector(newNotePressed:));
    newBtn.autoresizingMask = NSViewWidthSizable | NSViewMaxYMargin;
    [v addSubview:newBtn];

    NSButton *delBtn = YNMakeButton(@"Delete", NSMakeRect(18 + (w - 30) * 0.5, 48, (w - 30) * 0.5, 26), self, @selector(deleteNotePressed:));
    delBtn.autoresizingMask = NSViewMinXMargin | NSViewMaxYMargin;
    [v addSubview:delBtn];

    self.clickLabel = YNMakeLabel(@"Gesture area — Clicks: 0",
                                  NSMakeRect(12, 16, w - 24, 20),
                                  [NSFont systemFontOfSize:11.0],
                                  [NSColor colorWithCalibratedWhite:0.85 alpha:1.0]);
    self.clickLabel.autoresizingMask = NSViewWidthSizable | NSViewMaxYMargin;
    [v addSubview:self.clickLabel];

    NSClickGestureRecognizer *click = [[NSClickGestureRecognizer alloc] initWithTarget:self
                                                                                action:@selector(handleClick:)];
    NSPressGestureRecognizer *press = [[NSPressGestureRecognizer alloc] initWithTarget:self
                                                                                action:@selector(handleClick:)];
    [self.view addGestureRecognizer:click];
    [self.view addGestureRecognizer:press];
    [self applyFilter];
}

- (void)handleClick:(__unused NSClickGestureRecognizer *)sender
{
    self.clickCount++;
    if (self.clickLabel != nil) {
        self.clickLabel.stringValue = [NSString stringWithFormat:@"Gesture area — Clicks: %ld", (long)self.clickCount];
    }
}

- (void)materialChanged:(NSSegmentedControl *)sender
{
    if (sender.selectedSegment == 0) {
        self.vibrancyView.material = NSVisualEffectMaterialDark;
    } else {
        self.vibrancyView.material = NSVisualEffectMaterialLight;
    }
}

- (void)cycleVibrancyMaterial
{
    NSInteger next = (self.materialControl.selectedSegment == 0) ? 1 : 0;
    self.materialControl.selectedSegment = next;
    [self materialChanged:self.materialControl];
}

- (void)applyFilter
{
    NSString *query = self.searchField.stringValue ?: @"";
    [self.filteredNotes removeAllObjects];
    for (YNNoteItem *note in self.allNotes) {
        if (query.length == 0 ||
            [note.title localizedCaseInsensitiveContainsString:query] ||
            [note.body localizedCaseInsensitiveContainsString:query]) {
            [self.filteredNotes addObject:note];
        }
    }
    [self.tableView reloadData];
}

- (void)reloadNotes:(NSArray *)notes selectingNote:(YNNoteItem *)note
{
    self.allNotes = notes ?: @[];
    [self applyFilter];
    if (note != nil) {
        NSUInteger idx = [self.filteredNotes indexOfObjectIdenticalTo:note];
        if (idx != NSNotFound) {
            [self.tableView selectRowIndexes:[NSIndexSet indexSetWithIndex:idx] byExtendingSelection:NO];
        }
    }
}

- (YNNoteItem *)selectedNote
{
    NSInteger row = self.tableView.selectedRow;
    if (row >= 0 && row < (NSInteger)self.filteredNotes.count) {
        return self.filteredNotes[(NSUInteger)row];
    }
    return nil;
}

- (void)controlTextDidChange:(__unused NSNotification *)obj
{
    [self applyFilter];
}

- (void)newNotePressed:(__unused id)sender
{
    [self.sidebarDelegate sidebarDidRequestNewNote:self];
}

- (void)deleteNotePressed:(__unused id)sender
{
    [self.sidebarDelegate sidebarDidRequestDeleteNote:self];
}

- (NSInteger)numberOfRowsInTableView:(__unused NSTableView *)tableView
{
    return (NSInteger)self.filteredNotes.count;
}

- (id)tableView:(__unused NSTableView *)tableView objectValueForTableColumn:(__unused NSTableColumn *)tableColumn row:(NSInteger)row
{
    if (row >= 0 && row < (NSInteger)self.filteredNotes.count) {
        YNNoteItem *n = self.filteredNotes[(NSUInteger)row];
        return (n.title.length > 0) ? n.title : @"Untitled";
    }
    return @"";
}

- (void)tableViewSelectionDidChange:(__unused NSNotification *)notification
{
    [self.sidebarDelegate sidebar:self didSelectNote:[self selectedNote]];
}

@end

/* ========================================================================
 * Application Delegate: YosemiteNotesDelegate
 * ======================================================================== */

@interface YosemiteNotesDelegate : NSObject <NSApplicationDelegate, YNSidebarDelegate, YNNoteEditorDelegate>
@property (nonatomic, strong) NSWindow *window;
@property (nonatomic, strong) NSSplitViewController *splitVC;
@property (nonatomic, strong) NSTabViewController *tabVC;
@property (nonatomic, strong) SidebarViewController *sidebarVC;
@property (nonatomic, strong) NoteEditorViewController *editorVC;
@property (nonatomic, strong) FrameworkLabViewController *labVC;
@property (nonatomic, strong) SceneKitDemoViewController *scnVC;
@property (nonatomic, strong) SpriteKitDemoViewController *skVC;
@property (nonatomic, strong) AppKitLabViewController *appKitLabVC;
@property (nonatomic, strong) NSStatusItem *statusItem;
@property (nonatomic, strong) NSMutableArray *notes;
@property (nonatomic, assign) BOOL selfTestMode;
@property (nonatomic, assign) NSInteger initialTabIndex;
@property (nonatomic, assign) BOOL autoRunTests;
@end

@implementation YosemiteNotesDelegate

- (void)seedNotes
{
    self.notes = [NSMutableArray arrayWithObjects:
        [YNNoteItem noteWithTitle:@"Welcome to Yosemite Notes"
                             body:@"YosemiteNotes is a real-world OS X 10.10-only Cocoa app running via OSXFillins.\n\n"
                                   "Use the tabs above to explore:\n"
                                   "1. Notes — Editable note list, NSPathControl, NSDateIntervalFormatter, popover & share sheet.\n"
                                   "2. Framework Lab — Interactive tests for Foundation, System, NotificationCenter (NC), WebKit (WK/WebView), LocalAuth, CoreData, AVFoundation, CoreLocation, CoreWLAN, CoreBluetooth, CoreImage, and CoreServices/CoreText/Security.\n"
                                   "3. SceneKit 3D — Live SCNView with shimmed SCNAction & SCNMatrix4 operations.\n"
                                   "4. SpriteKit 2D — Live SKView with SKShapeNode factories and keyed subscripting.\n"
                                   "5. AppKit & Gestures — Click/Press/Pan/Magnify/Rotate gestures, NSVisualEffectView materials, weighted fonts, and modal/sheet/popover demos."],
        [YNNoteItem noteWithTitle:@"Framework Lab Quick Guide"
                             body:@"Shimmed frameworks tested in YosemiteNotes:\n"
                                   "- Foundation & System (QoS, dispatch_block_*, formatters, NSUserActivity, NSItemProvider)\n"
                                   "- NotificationCenter (NCWidgetController, List & Search View Controllers)\n"
                                   "- LocalAuthentication (honest Touch ID unavailable status on 10.9)\n"
                                   "- CoreData (NSBatchUpdateRequest & NSAsynchronousFetchRequest)\n"
                                   "- AVFoundation, CoreLocation, CoreWLAN, CoreBluetooth (relocated shim), CoreImage\n"
                                   "- CoreServices, CoreText (CTRubyAnnotation), Security (SecAccessControl)\n\n"
                                   "Intentionally unshimmed:\n"
                                   "- WKWebView (WebKit2 multi-process XPC). Use the Framework Lab button to preview legacy WebView instead."],
        [YNNoteItem noteWithTitle:@"SceneKit & SpriteKit Notes"
                             body:@"SceneKit 3D:\n"
                                   "- Drag inside the viewport to orbit the camera.\n"
                                   "- Trigger Rotate, Scale Pulse, Move, Fade, and Sequence SCNActions.\n\n"
                                   "SpriteKit 2D:\n"
                                   "- Spawn circles, rounded rects, and triangles via 10.10 SKShapeNode factories.\n"
                                   "- Test SKNode keyed subscripting (scene[@\"shape_.*\"])."],
        nil];
}

- (void)buildMainMenu
{
    NSMenu *mainMenu = [[NSMenu alloc] init];

    /* YosemiteNotes App menu */
    NSMenuItem *appMenuItem = [[NSMenuItem alloc] init];
    NSMenu *appMenu = [[NSMenu alloc] initWithTitle:@"YosemiteNotes"];
    [appMenu addItemWithTitle:@"About YosemiteNotes" action:@selector(showAboutSheet:) keyEquivalent:@""].target = self;
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItemWithTitle:@"Hide YosemiteNotes" action:@selector(hide:) keyEquivalent:@"h"];
    NSMenuItem *hideOthers = [appMenu addItemWithTitle:@"Hide Others" action:@selector(hideOtherApplications:) keyEquivalent:@"h"];
    hideOthers.keyEquivalentModifierMask = NSCommandKeyMask | NSAlternateKeyMask;
    [appMenu addItemWithTitle:@"Show All" action:@selector(unhideAllApplications:) keyEquivalent:@""];
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItemWithTitle:@"Quit YosemiteNotes" action:@selector(terminate:) keyEquivalent:@"q"];
    appMenuItem.submenu = appMenu;
    [mainMenu addItem:appMenuItem];

    /* File menu */
    NSMenuItem *fileMenuItem = [[NSMenuItem alloc] init];
    NSMenu *fileMenu = [[NSMenu alloc] initWithTitle:@"File"];
    [fileMenu addItemWithTitle:@"New Note" action:@selector(menuNewNote:) keyEquivalent:@"n"].target = self;
    [fileMenu addItemWithTitle:@"Delete Note" action:@selector(menuDeleteNote:) keyEquivalent:@"\b"].target = self;
    [fileMenu addItem:[NSMenuItem separatorItem]];
    [fileMenu addItemWithTitle:@"Run All Framework Tests" action:@selector(menuRunAllTests:) keyEquivalent:@"r"].target = self;
    [fileMenu addItem:[NSMenuItem separatorItem]];
    [fileMenu addItemWithTitle:@"Close Window" action:@selector(performClose:) keyEquivalent:@"w"];
    fileMenuItem.submenu = fileMenu;
    [mainMenu addItem:fileMenuItem];

    /* Edit menu (First Responder chain) */
    NSMenuItem *editMenuItem = [[NSMenuItem alloc] init];
    NSMenu *editMenu = [[NSMenu alloc] initWithTitle:@"Edit"];
    [editMenu addItemWithTitle:@"Undo" action:@selector(undo:) keyEquivalent:@"z"];
    [editMenu addItemWithTitle:@"Redo" action:@selector(redo:) keyEquivalent:@"Z"];
    [editMenu addItem:[NSMenuItem separatorItem]];
    [editMenu addItemWithTitle:@"Cut" action:@selector(cut:) keyEquivalent:@"x"];
    [editMenu addItemWithTitle:@"Copy" action:@selector(copy:) keyEquivalent:@"c"];
    [editMenu addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"];
    [editMenu addItemWithTitle:@"Select All" action:@selector(selectAll:) keyEquivalent:@"a"];
    editMenuItem.submenu = editMenu;
    [mainMenu addItem:editMenuItem];

    /* View menu */
    NSMenuItem *viewMenuItem = [[NSMenuItem alloc] init];
    NSMenu *viewMenu = [[NSMenu alloc] initWithTitle:@"View"];
    NSMenuItem *toggleSide = [viewMenu addItemWithTitle:@"Toggle Sidebar" action:@selector(menuToggleSidebar:) keyEquivalent:@"s"];
    toggleSide.keyEquivalentModifierMask = NSCommandKeyMask | NSControlKeyMask;
    toggleSide.target = self;
    NSMenuItem *cycleVib = [viewMenu addItemWithTitle:@"Cycle Sidebar Vibrancy" action:@selector(menuCycleVibrancy:) keyEquivalent:@"v"];
    cycleVib.keyEquivalentModifierMask = NSCommandKeyMask | NSAlternateKeyMask;
    cycleVib.target = self;
    [viewMenu addItem:[NSMenuItem separatorItem]];

    NSArray *tabTitles = @[ @"Notes", @"Framework Lab", @"SceneKit 3D", @"SpriteKit 2D", @"AppKit & Gestures" ];
    for (NSUInteger i = 0; i < tabTitles.count; i++) {
        NSString *key = [NSString stringWithFormat:@"%lu", (unsigned long)(i + 1)];
        NSMenuItem *tabItem = [viewMenu addItemWithTitle:tabTitles[i] action:@selector(menuSelectTab:) keyEquivalent:key];
        tabItem.tag = (NSInteger)i;
        tabItem.target = self;
    }
    viewMenuItem.submenu = viewMenu;
    [mainMenu addItem:viewMenuItem];

    /* Window menu */
    NSMenuItem *winMenuItem = [[NSMenuItem alloc] init];
    NSMenu *winMenu = [[NSMenu alloc] initWithTitle:@"Window"];
    [winMenu addItemWithTitle:@"Minimize" action:@selector(performMiniaturize:) keyEquivalent:@"m"];
    [winMenu addItemWithTitle:@"Zoom" action:@selector(performZoom:) keyEquivalent:@""];
    [winMenu addItem:[NSMenuItem separatorItem]];
    [winMenu addItemWithTitle:@"Bring All to Front" action:@selector(arrangeInFront:) keyEquivalent:@""];
    winMenuItem.submenu = winMenu;
    [mainMenu addItem:winMenuItem];

    [NSApplication sharedApplication].mainMenu = mainMenu;
    [NSApplication sharedApplication].windowsMenu = winMenu;
}

- (void)buildStatusItem
{
    self.statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
    if (self.statusItem.button != nil) {
        self.statusItem.button.title = @"YN";
        self.statusItem.button.frame = NSMakeRect(0.0, 0.0, 36.0, 22.0);
    }
    NSMenu *statusMenu = [[NSMenu alloc] initWithTitle:@"YosemiteNotes"];
    [statusMenu addItemWithTitle:@"Show YosemiteNotes" action:@selector(menuShowWindow:) keyEquivalent:@""].target = self;
    [statusMenu addItemWithTitle:@"New Note" action:@selector(menuNewNote:) keyEquivalent:@""].target = self;
    [statusMenu addItemWithTitle:@"Run All Framework Tests" action:@selector(menuRunAllTests:) keyEquivalent:@""].target = self;
    [statusMenu addItemWithTitle:@"Toggle Status Button Disabled" action:@selector(menuToggleStatusDisabled:) keyEquivalent:@""].target = self;
    [statusMenu addItem:[NSMenuItem separatorItem]];
    [statusMenu addItemWithTitle:@"Quit" action:@selector(terminate:) keyEquivalent:@""];
    self.statusItem.menu = statusMenu;
}

- (void)buildUI
{
    [self seedNotes];
    [self buildMainMenu];

    NSUInteger style = NSTitledWindowMask | NSClosableWindowMask |
                       NSMiniaturizableWindowMask | NSResizableWindowMask |
                       NSFullSizeContentViewWindowMask;
    self.window = [[NSWindow alloc] initWithContentRect:NSMakeRect(160, 120, 980, 640)
                                              styleMask:style
                                                backing:NSBackingStoreBuffered
                                                  defer:NO];
    self.window.minSize = NSMakeSize(760, 480);
    self.window.title = @"Yosemite Notes";
    self.window.titlebarAppearsTransparent = YES;
    self.window.titleVisibility = NSWindowTitleHidden;

    NSTitlebarAccessoryViewController *accessory = [[NSTitlebarAccessoryViewController alloc] init];
    NSView *accView = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 170, 24)];
    NSButton *runBtn = YNMakeButton(@"Run All Tests", NSMakeRect(6, 1, 108, 22), self, @selector(menuRunAllTests:));
    runBtn.font = [NSFont systemFontOfSize:11.0];
    NSTextField *badge = YNMakeLabel(@"10.10", NSMakeRect(118, 4, 46, 16), [NSFont boldSystemFontOfSize:10.0], [NSColor secondaryLabelColor]);
    [accView addSubview:runBtn];
    [accView addSubview:badge];
    accessory.view = accView;
    accessory.layoutAttribute = NSLayoutAttributeRight;
    [self.window addTitlebarAccessoryViewController:accessory];

    self.sidebarVC = [[SidebarViewController alloc] init];
    self.sidebarVC.sidebarDelegate = self;

    self.editorVC = [[NoteEditorViewController alloc] init];
    self.editorVC.editorDelegate = self;

    self.labVC = [[FrameworkLabViewController alloc] init];
    self.scnVC = [[SceneKitDemoViewController alloc] init];
    self.skVC = [[SpriteKitDemoViewController alloc] init];
    self.appKitLabVC = [[AppKitLabViewController alloc] init];

    self.tabVC = [[NSTabViewController alloc] init];
    NSArray *vcs = @[ self.editorVC, self.labVC, self.scnVC, self.skVC, self.appKitLabVC ];
    for (NSViewController *vc in vcs) {
        NSTabViewItem *tabItem = [NSTabViewItem tabViewItemWithViewController:vc];
        tabItem.label = vc.title;
        [self.tabVC addTabViewItem:tabItem];
    }

    self.splitVC = [[NSSplitViewController alloc] init];
    self.splitVC.title = @"Yosemite Notes";
    NSSplitViewItem *sideItem = [NSSplitViewItem splitViewItemWithViewController:self.sidebarVC];
    sideItem.canCollapse = YES;
    NSSplitViewItem *mainItem = [NSSplitViewItem splitViewItemWithViewController:self.tabVC];
    [self.splitVC addSplitViewItem:sideItem];
    [self.splitVC addSplitViewItem:mainItem];

    self.window.contentViewController = self.splitVC;

    [self buildStatusItem];
    self.appKitLabVC.statusItemRef = self.statusItem;

    /* Load sidebar & initial note */
    (void)self.sidebarVC.view;
    YNNoteItem *firstNote = self.notes.firstObject;
    [self.sidebarVC reloadNotes:self.notes selectingNote:firstNote];
    [self.editorVC displayNote:firstNote];

    if (!self.selfTestMode) {
        [self.splitVC.splitView setPosition:246.0 ofDividerAtIndex:0];
        [self.window center];
    }
}

/* Menu / StatusItem Actions */

- (void)showAboutSheet:(__unused id)sender
{
    YNInfoPanelViewController *aboutVC = [[YNInfoPanelViewController alloc] init];
    aboutVC.preferredContentSize = NSMakeSize(400, 180);
    aboutVC.heading = @"YosemiteNotes 1.0";
    aboutVC.showsDismissButton = YES;
    aboutVC.detailText =
        @"Real-world OS X 10.10-only Cocoa desktop application.\n\n"
         "Built strictly against MacOSX10.10.sdk with zero OSXFillins imports or symbols.\n"
         "Provides an interactive testbed for shimmed Yosemite frameworks on OS X 10.9 Mavericks.";
    [self.splitVC presentViewControllerAsSheet:aboutVC];
}

- (void)menuShowWindow:(__unused id)sender
{
    [self.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (void)menuNewNote:(__unused id)sender
{
    [self sidebarDidRequestNewNote:self.sidebarVC];
}

- (void)menuDeleteNote:(__unused id)sender
{
    [self sidebarDidRequestDeleteNote:self.sidebarVC];
}

- (void)menuRunAllTests:(__unused id)sender
{
    self.tabVC.selectedTabViewItemIndex = 1;
    (void)self.labVC.view;
    [self.labVC runAllTestsWithReset:YES];
}

- (void)menuToggleSidebar:(__unused id)sender
{
    NSSplitViewItem *first = self.splitVC.splitViewItems.firstObject;
    if (first != nil) {
        first.collapsed = !first.isCollapsed;
        first.viewController.view.hidden = first.isCollapsed;
        [self.splitVC.splitView adjustSubviews];
    }
}

- (void)menuCycleVibrancy:(__unused id)sender
{
    [self.sidebarVC cycleVibrancyMaterial];
}

- (void)menuSelectTab:(NSMenuItem *)sender
{
    if (sender.tag >= 0 && sender.tag < (NSInteger)self.tabVC.tabViewItems.count) {
        self.tabVC.selectedTabViewItemIndex = sender.tag;
    }
}

- (void)menuToggleStatusDisabled:(__unused id)sender
{
    if (self.statusItem.button != nil) {
        self.statusItem.button.appearsDisabled = !self.statusItem.button.appearsDisabled;
    }
}

/* YNSidebarDelegate & YNNoteEditorDelegate */

- (void)sidebar:(__unused SidebarViewController *)sidebar didSelectNote:(YNNoteItem *)note
{
    [self.editorVC displayNote:note];
}

- (void)sidebarDidRequestNewNote:(__unused SidebarViewController *)sidebar
{
    NSString *title = [NSString stringWithFormat:@"New Note %lu", (unsigned long)(self.notes.count + 1)];
    YNNoteItem *note = [YNNoteItem noteWithTitle:title body:@""];
    [self.notes addObject:note];
    [self.sidebarVC reloadNotes:self.notes selectingNote:note];
    [self.editorVC displayNote:note];
    self.tabVC.selectedTabViewItemIndex = 0;
}

- (void)sidebarDidRequestDeleteNote:(__unused SidebarViewController *)sidebar
{
    YNNoteItem *selected = [self.sidebarVC selectedNote];
    if (selected == nil) {
        return;
    }
    [self.notes removeObjectIdenticalTo:selected];
    YNNoteItem *next = self.notes.firstObject;
    [self.sidebarVC reloadNotes:self.notes selectingNote:next];
    [self.editorVC displayNote:next];
}

- (void)noteEditor:(__unused NoteEditorViewController *)editor didUpdateNote:(__unused YNNoteItem *)note
{
    [self.sidebarVC.tableView reloadData];
}

/* Self-Test */

- (void)runSelfTestAndExit
{
    CHECK(self.window != nil, "window is nil");
    NSMenu *mainMenu = [NSApplication sharedApplication].mainMenu;
    CHECK(mainMenu != nil && mainMenu.itemArray.count >= 5, "mainMenu missing expected menus");
    CHECK([self.window.title isEqualToString:@"Yosemite Notes"], "window title mismatch");
    CHECK([NSColor labelColor] != nil, "labelColor is nil");
    CHECK([NSColor secondaryLabelColor] != nil, "secondaryLabelColor is nil");
    CHECK([NSColor tertiaryLabelColor] != nil, "tertiaryLabelColor is nil");
    CHECK([NSColor quaternaryLabelColor] != nil, "quaternaryLabelColor is nil");

    /* Trigger view loading across all tabs & layout */
    (void)self.sidebarVC.view;
    (void)self.editorVC.view;
    (void)self.labVC.view;
    (void)self.scnVC.view;
    (void)self.skVC.view;
    (void)self.appKitLabVC.view;
    [self.window layoutIfNeeded];

    CHECK(self.splitVC.splitViewItems.count == 2, "expected 2 splitViewItems");
    CHECK(self.splitVC.splitView.subviews.count == 2, "expected 2 subviews inside NSSplitView");
    CHECK(self.tabVC.tabViewItems.count == 5, "expected 5 tabViewItems");
    CHECK(self.sidebarVC.vibrancyView.allowsVibrancy, "NSVisualEffectView should allow vibrancy");
    CHECK(self.sidebarVC.view.gestureRecognizers.count == 2, "expected 2 sidebar gesture recognizers");
    CHECK(self.appKitLabVC.canvasView.gestureRecognizers.count == 5, "expected 5 canvas gesture recognizers");
    CHECK(self.editorVC.titleLabel != nil && self.editorVC.bodyLabel != nil, "editor labels missing");
    CHECK(self.editorVC.pathControl.pathItems.count == 3, "expected 3 pathControl items");

    NSPathControlItem *pathItem = [[NSPathControlItem alloc] init];
    pathItem.title = @"Notes";
    CHECK([pathItem.title isEqualToString:@"Notes"], "NSPathControlItem title mismatch");

    NSAccessibilityElement *axElem = [NSAccessibilityElement accessibilityElementWithRole:NSAccessibilityButtonRole
                                                                                    frame:NSMakeRect(0, 0, 24, 24)
                                                                                    label:@"New Note"
                                                                                   parent:self.window.contentView];
    CHECK(axElem != nil, "NSAccessibilityElement creation failed");

    BOOL allFrameworksOk = [self.labVC runAllTestsWithReset:YES];
    printf("%s", self.labVC.bufferedLog.UTF8String);
    CHECK(allFrameworksOk, "One or more framework lab checks failed");

    CHECK([self.scnVC verifySceneKitMatrixAndEnumeration], "SceneKit verification failed");
    CHECK([self.skVC verifySpriteKitShapesAndSubscript], "SpriteKit verification failed");

    if (self.statusItem != nil) {
        [[NSStatusBar systemStatusBar] removeStatusItem:self.statusItem];
    }

    printf("YosemiteNotes --self-test: ALL CHECKS PASSED\n");
    exit(0);
}

/* NSApplicationDelegate */

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(__unused NSApplication *)sender
{
    return YES;
}

- (void)applicationDidFinishLaunching:(__unused NSNotification *)notification
{
    if (self.selfTestMode) {
        @try {
            [self buildUI];
            [self runSelfTestAndExit];
        } @catch (NSException *ex) {
            fprintf(stderr, "FAIL: uncaught exception %s: %s\n",
                    ex.name.UTF8String, ex.reason.UTF8String);
            exit(1);
        }
    } else {
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [self buildUI];
        if (self.initialTabIndex > 0 && self.initialTabIndex < (NSInteger)self.tabVC.tabViewItems.count) {
            self.tabVC.selectedTabViewItemIndex = self.initialTabIndex;
        }
        if (self.autoRunTests) {
            (void)self.labVC.view;
            [self.labVC runAllTestsWithReset:YES];
        }
        [self.window makeKeyAndOrderFront:nil];
        [NSApp activateIgnoringOtherApps:YES];
    }
}

@end

int main(int argc, const char *argv[])
{
    @autoreleasepool {
        BOOL selfTest = NO;
        BOOL autoRunTests = NO;
        NSInteger initialTab = 0;
        for (int i = 1; i < argc; i++) {
            if (strcmp(argv[i], "--self-test") == 0) {
                selfTest = YES;
            } else if (strcmp(argv[i], "--run-tests") == 0) {
                autoRunTests = YES;
            } else if (strcmp(argv[i], "--tab") == 0 && i + 1 < argc) {
                initialTab = strtol(argv[++i], NULL, 10);
            }
        }
        NSApplication *app = [NSApplication sharedApplication];
        YosemiteNotesDelegate *delegate = [[YosemiteNotesDelegate alloc] init];
        delegate.selfTestMode = selfTest;
        delegate.autoRunTests = autoRunTests;
        delegate.initialTabIndex = initialTab;
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
