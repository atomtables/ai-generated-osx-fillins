#import "ATNSWindowFullSizeAndShadowCompatibility.h"

#import "ATNSViewControllerCompatibility.h"
#import <QuartzCore/QuartzCore.h>
#import <math.h>
#import <objc/runtime.h>

/* ============================================================================
 * OS X 10.10 Window Chrome & Shadow Compatibility on OS X 10.9 Mavericks
 *
 * 1. NSFullSizeContentViewWindowMask (1 << 15) + titlebarAppearsTransparent +
 *    titleVisibility:
 *    - Expands contentView to cover the entire window frame (no extra 22px
 *      opaque Mavericks titlebar pushing tab strips / content down).
 *    - Suppresses 10.9 NSThemeFrame titlebar background, title string, and
 *      separator drawing when titlebarAppearsTransparent / NSWindowTitleHidden
 *      is active.
 *    - Hides the legacy 10.9 top-right fullscreen arrows button on full-size
 *      windows (10.10 integrated fullscreen into the green traffic light).
 *    - Vertically centers close/minimize/zoom buttons inside _titlebarHeight
 *      (honoring _shouldCenterTrafficLights / tall titlebars like Chrome's tab
 *      strip), enables layer-backing on them, and keeps them ordered above
 *      layer-backed contentView so they remain visible and interactive.
 *    - Clips layer-backed full-size contentView layers to Mavericks' window
 *      corner radius when not in fullscreen.
 *
 * 2. Layer-backed non-opaque borderless/frameless window shadows:
 *    - On OS X 10.9, WindowServer derives drop shadows for non-opaque windows
 *      solely from the Quartz/AppKit backing store alpha, ignoring CoreAnimation
 *      CALayerHost / IOSurface sublayers (which 10.10 WindowServer inspects).
 *    - For non-opaque windows with hasShadow == YES, transparent background,
 *      and a layer-backed contentView (e.g. Chromium Views bubbles/popups),
 *      inserts a non-layer-backed hit-test-transparent backing view underneath
 *      contentView that paints a subtly inset rounded-rect silhouette into the
 *      Quartz backing store so Mavericks WindowServer casts a real native
 *      drop shadow without bleeding around rounded corners.
 * ============================================================================ */

@interface NSObject (ATPrivateThemeFrameMethods)
- (NSUInteger)styleMask;
- (CGFloat)_titlebarHeight;
- (BOOL)_shouldCenterTrafficLights;
- (NSRect)contentRect;
- (NSRect)_contentRectExcludingToolbar;
- (NSRect)_contentRectIncludingToolbarAtHome;
- (NSRect)contentRectForFrameRect:(NSRect)frameRect styleMask:(NSUInteger)styleMask;
- (NSRect)frameRectForContentRect:(NSRect)contentRect styleMask:(NSUInteger)styleMask;
- (NSPoint)_closeButtonOrigin;
- (CGFloat)roundedCornerRadius;
- (void)_updateMouseTracking;
- (void)_tileTitlebarAndRedisplay:(BOOL)redisplay;
- (void)_updateButtons;
- (void)_updateButtonState;
- (void)_setMouseEnteredGroup:(BOOL)group entered:(BOOL)entered;
- (void)_drawTitleBar:(NSRect)rect;
- (void)_drawTitleBarBackgroundInClipRect:(NSRect)rect;
- (void)_drawTitleStringInClip:(NSRect)rect;
- (BOOL)_needsTitlebarSeparator;
@end

static BOOL ATIsFullSizeStyleMask(NSUInteger styleMask)
{
    return (styleMask & NSFullSizeContentViewWindowMask) != 0;
}

static BOOL ATWindowHasFullSizeContent(NSWindow *window)
{
    return window != nil && ATIsFullSizeStyleMask([window styleMask]);
}

static CGFloat ATThemeFrameTitlebarHeight(NSView *themeFrame)
{
    if (themeFrame != nil && [themeFrame respondsToSelector:@selector(_titlebarHeight)]) {
        CGFloat h = [(id)themeFrame _titlebarHeight];
        if (h >= 0.0 && isfinite(h)) {
            return h;
        }
    }
    return 22.0;
}

static BOOL ATThemeFrameShouldCenterTrafficLights(NSView *themeFrame, CGFloat titlebarHeight)
{
    if (themeFrame != nil && [themeFrame respondsToSelector:@selector(_shouldCenterTrafficLights)]) {
        if ([(id)themeFrame _shouldCenterTrafficLights]) {
            return YES;
        }
    }
    return titlebarHeight > 26.0;
}

/* Re-entrancy guard when reordering themeFrame subviews */
static BOOL gATReorderingThemeSubviews = NO;

typedef struct {
    __unsafe_unretained NSView *buttons[3];
} ATTrafficLightSortCtx;

static NSComparisonResult ATSortTrafficLightsAboveContent(id view1, id view2, void *context)
{
    ATTrafficLightSortCtx *ctx = (ATTrafficLightSortCtx *)context;
    BOOL isBtn1 = (view1 == ctx->buttons[0] || view1 == ctx->buttons[1] || view1 == ctx->buttons[2]);
    BOOL isBtn2 = (view2 == ctx->buttons[0] || view2 == ctx->buttons[1] || view2 == ctx->buttons[2]);
    if (isBtn1 == isBtn2) {
        return NSOrderedSame;
    }
    /* Non-button views (including contentView) come first; traffic lights come last (on top). */
    return isBtn1 ? NSOrderedDescending : NSOrderedAscending;
}

static void ATLayoutFullSizeTitlebarButtons(NSView *themeFrame)
{
    if (themeFrame == nil || gATReorderingThemeSubviews) {
        return;
    }
    NSWindow *window = [themeFrame window];
    if (!ATWindowHasFullSizeContent(window)) {
        return;
    }

    NSUInteger style = [window styleMask];
    BOOL isFullScreen = (style & NSFullScreenWindowMask) != 0;
    NSView *contentView = [window contentView];

    /* Ensure contentView fills the full themeFrame bounds. */
    NSRect bounds = [themeFrame bounds];
    if (contentView != nil && [contentView superview] == themeFrame) {
        if (!NSEqualRects([contentView frame], bounds) && NSWidth(bounds) > 0.0 && NSHeight(bounds) > 0.0) {
            [contentView setFrame:bounds];
        }
        /* Clip full-size layer-backed contentView to Mavericks' exact window corner radius when windowed. */
        if ([contentView wantsLayer] && [contentView layer] != nil) {
            CALayer *layer = [contentView layer];
            CGFloat cornerR = 4.0;
            if ([themeFrame respondsToSelector:@selector(roundedCornerRadius)]) {
                CGFloat tfRadius = [(id)themeFrame roundedCornerRadius];
                if (tfRadius > 0.0 && isfinite(tfRadius)) {
                    cornerR = tfRadius;
                }
            }
            CGFloat targetRadius = isFullScreen ? 0.0 : cornerR;
            if (fabs([layer cornerRadius] - targetRadius) > 0.01) {
                [layer setCornerRadius:targetRadius];
            }
            if (!isFullScreen && ![layer masksToBounds]) {
                [layer setMasksToBounds:YES];
            }
        }
    }

    /* Hide legacy 10.9 top-right double-arrow fullscreen button on 10.10 full-size windows. */
    NSButton *fsBtn = [window standardWindowButton:NSWindowFullScreenButton];
    if (fsBtn != nil && ![fsBtn isHidden]) {
        [fsBtn setHidden:YES];
    }

    NSButton *closeBtn = [window standardWindowButton:NSWindowCloseButton];
    NSButton *minBtn = [window standardWindowButton:NSWindowMiniaturizeButton];
    NSButton *zoomBtn = [window standardWindowButton:NSWindowZoomButton];
    NSButton *buttons[3] = { closeBtn, minBtn, zoomBtn };

    CGFloat titlebarH = ATThemeFrameTitlebarHeight(themeFrame);
    if (titlebarH < 22.0) {
        titlebarH = 22.0;
    }
    BOOL centerLights = ATThemeFrameShouldCenterTrafficLights(themeFrame, titlebarH);
    CGFloat btnH = (closeBtn != nil && NSHeight([closeBtn frame]) > 0.0) ? NSHeight([closeBtn frame]) : 16.0;
    CGFloat targetY = centerLights
        ? floor(NSHeight(bounds) - titlebarH * 0.5 - btnH * 0.5)
        : floor(NSHeight(bounds) - 22.0 * 0.5 - btnH * 0.5);
    CGFloat baseX = (titlebarH > 28.0) ? 12.0 : 7.0;
    CGFloat spacing = 20.0;

    gATReorderingThemeSubviews = YES;
    BOOL needsSort = NO;
    BOOL movedAnyButton = NO;
    NSArray *subs = [themeFrame subviews];
    NSUInteger cvIdx = (contentView != nil) ? [subs indexOfObjectIdenticalTo:contentView] : NSNotFound;

    for (int i = 0; i < 3; i++) {
        NSButton *btn = buttons[i];
        if (btn == nil) {
            continue;
        }
        NSRect f = [btn frame];
        f.origin.x = baseX + (CGFloat)i * spacing;
        f.origin.y = targetY;
        if (!NSEqualRects([btn frame], f)) {
            [btn setFrame:f];
            movedAnyButton = YES;
        }
        /* Match layer-backing and z-order above contentView so buttons stay visible and clickable
         * on top of CALayerHost / IOSurface content views. */
        if (contentView != nil && [contentView wantsLayer]) {
            if (![btn wantsLayer]) {
                [btn setWantsLayer:YES];
            }
            if ([btn layer] != nil) {
                [[btn layer] setZPosition:100.0];
            }
        }
        if (cvIdx != NSNotFound && [btn superview] == themeFrame) {
            NSUInteger btnIdx = [subs indexOfObjectIdenticalTo:btn];
            if (btnIdx != NSNotFound && btnIdx < cvIdx) {
                needsSort = YES;
            }
        }
    }
    if (needsSort) {
        ATTrafficLightSortCtx ctx = { { closeBtn, minBtn, zoomBtn } };
        [themeFrame sortSubviewsUsingFunction:ATSortTrafficLightsAboveContent context:&ctx];
    }
    if (movedAnyButton && [themeFrame respondsToSelector:@selector(_updateMouseTracking)]) {
        [(id)themeFrame _updateMouseTracking];
    }
    gATReorderingThemeSubviews = NO;
}

/* ============================================================================
 * Layer-backed frameless/bubble window shadow backing view
 * ============================================================================ */

@interface ATLayerWindowShadowBackingView : NSView
@end

@implementation ATLayerWindowShadowBackingView

- (BOOL)isOpaque
{
    return NO;
}

- (NSView *)hitTest:(__unused NSPoint)aPoint
{
    /* Completely transparent to mouse/scroll/hit-testing. */
    return nil;
}

- (void)drawRect:(__unused NSRect)dirtyRect
{
    NSRect bounds = [self bounds];
    if (NSWidth(bounds) < 8.0 || NSHeight(bounds) < 8.0) {
        return;
    }
    /* Inset slightly so the backing silhouette never peeks outside antialiased
     * rounded corners of the CALayerHost bubble drawn above it. */
    NSRect inset = NSInsetRect(bounds, 1.5, 1.5);
    CGFloat maxR = MIN(NSWidth(inset), NSHeight(inset)) * 0.25;
    CGFloat radius = MIN(7.0, maxR);
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:inset xRadius:radius yRadius:radius];
    [[NSColor colorWithCalibratedWhite:1.0 alpha:0.98] setFill];
    [path fill];
}

@end

static char ATWindowShadowBackingViewKey;

static BOOL ATWindowNeedsLayerShadowBacking(NSWindow *window)
{
    if (window == nil || [window isOpaque] || ![window hasShadow]) {
        return NO;
    }
    NSView *cv = [window contentView];
    if (cv == nil || ![cv wantsLayer]) {
        return NO;
    }
    NSView *frameView = [cv superview];
    if (frameView == nil) {
        return NO;
    }
    NSRect bounds = [frameView bounds];
    if (NSWidth(bounds) < 24.0 || NSHeight(bounds) < 24.0) {
        return NO;
    }
    NSColor *bg = [window backgroundColor];
    CGFloat alpha = 1.0;
    if (bg != nil) {
        NSColor *rgb = [bg colorUsingColorSpaceName:NSCalibratedRGBColorSpace];
        if (rgb != nil) {
            alpha = [rgb alphaComponent];
        } else {
            alpha = [bg alphaComponent];
        }
    }
    if (alpha >= 0.05) {
        return NO;
    }
    /* Only apply to borderless / frameless windows (no visible titlebar chrome). */
    NSUInteger style = [window styleMask];
    if ((style & NSTitledWindowMask) != 0) {
        CGFloat th = ATThemeFrameTitlebarHeight(frameView);
        if (th > 0.5 && !ATIsFullSizeStyleMask(style)) {
            return NO;
        }
    }
    return YES;
}

static void ATUpdateWindowShadowBacking(NSWindow *window)
{
    if (window == nil) {
        return;
    }
    ATLayerWindowShadowBackingView *existing = objc_getAssociatedObject(window, &ATWindowShadowBackingViewKey);
    BOOL needed = ATWindowNeedsLayerShadowBacking(window);
    if (!needed) {
        if (existing != nil) {
            [existing removeFromSuperview];
            objc_setAssociatedObject(window, &ATWindowShadowBackingViewKey, nil, OBJC_ASSOCIATION_ASSIGN);
        }
        return;
    }

    NSView *cv = [window contentView];
    NSView *frameView = [cv superview];
    if (frameView == nil) {
        return;
    }

    if (existing == nil) {
        existing = [[ATLayerWindowShadowBackingView alloc] initWithFrame:[frameView bounds]];
        [existing setAutoresizingMask:(NSViewWidthSizable | NSViewHeightSizable)];
        [existing setWantsLayer:NO];
        objc_setAssociatedObject(window, &ATWindowShadowBackingViewKey, existing, OBJC_ASSOCIATION_RETAIN);
    }
    if (!NSEqualRects([existing frame], [frameView bounds])) {
        [existing setFrame:[frameView bounds]];
    }
    if ([existing superview] != frameView) {
        [frameView addSubview:existing positioned:NSWindowBelow relativeTo:cv];
    }
    [existing setNeedsDisplay:YES];
    [window invalidateShadow];
}

static void ATInvalidateFullSizeTrafficLightLayers(NSWindow *window)
{
    if (!ATWindowHasFullSizeContent(window)) {
        return;
    }
    NSButton *buttons[3] = {
        [window standardWindowButton:NSWindowCloseButton],
        [window standardWindowButton:NSWindowMiniaturizeButton],
        [window standardWindowButton:NSWindowZoomButton],
    };
    for (int i = 0; i < 3; i++) {
        if (buttons[i] != nil && [buttons[i] wantsLayer]) {
            [buttons[i] setNeedsDisplay:YES];
        }
    }
}

/* ============================================================================
 * Original IMP storage & swizzled implementations
 * ============================================================================ */

static NSRect (*gOrigWinClassContentRect)(id, SEL, NSRect, NSUInteger);
static NSRect (*gOrigWinClassFrameRect)(id, SEL, NSRect, NSUInteger);
static NSRect (*gOrigWinInstContentRect)(id, SEL, NSRect);
static NSRect (*gOrigWinInstFrameRect)(id, SEL, NSRect);
static void   (*gOrigWinSetContentView)(id, SEL, NSView *);
static void   (*gOrigWinOrderWindow)(id, SEL, NSWindowOrderingMode, NSInteger);
static void   (*gOrigWinSetHasShadow)(id, SEL, BOOL);
static void   (*gOrigWinSetOpaque)(id, SEL, BOOL);
static void   (*gOrigWinSetFrameDisplay)(id, SEL, NSRect, BOOL);
static void   (*gOrigWinBecomeKey)(id, SEL);
static void   (*gOrigWinResignKey)(id, SEL);
static void   (*gOrigWinBecomeMain)(id, SEL);
static void   (*gOrigWinResignMain)(id, SEL);

static NSRect (*gOrigTFClassContentRect)(id, SEL, NSRect, NSUInteger);
static NSRect (*gOrigTFClassFrameRect)(id, SEL, NSRect, NSUInteger);
static NSRect (*gOrigTFInstContentRectForFrame)(id, SEL, NSRect, NSUInteger);
static NSRect (*gOrigTFInstFrameRectForContent)(id, SEL, NSRect, NSUInteger);
static NSRect (*gOrigTFContentRect)(id, SEL);
static NSRect (*gOrigTFContentRectExclToolbar)(id, SEL);
static NSRect (*gOrigTFContentRectInclToolbar)(id, SEL);
static NSPoint (*gOrigTFCloseButtonOrigin)(id, SEL);
static void   (*gOrigTFTileTitlebar)(id, SEL, BOOL);
static void   (*gOrigTFUpdateButtons)(id, SEL);
static void   (*gOrigTFUpdateButtonState)(id, SEL);
static void   (*gOrigTFSetMouseEnteredGroup)(id, SEL, BOOL, BOOL);
static void   (*gOrigTFSetFrameSize)(id, SEL, NSSize);
static void   (*gOrigTFDrawTitleBar)(id, SEL, NSRect);
static void   (*gOrigTFDrawTitleBarBG)(id, SEL, NSRect);
static void   (*gOrigTFDrawTitleString)(id, SEL, NSRect);
static BOOL   (*gOrigTFNeedsTitlebarSep)(id, SEL);

/* NSWindow class methods */
static NSRect ATSwizWinClassContentRect(id self, SEL _cmd, NSRect frameRect, NSUInteger styleMask)
{
    if (ATIsFullSizeStyleMask(styleMask)) {
        return frameRect;
    }
    return gOrigWinClassContentRect(self, _cmd, frameRect, styleMask);
}

static NSRect ATSwizWinClassFrameRect(id self, SEL _cmd, NSRect contentRect, NSUInteger styleMask)
{
    if (ATIsFullSizeStyleMask(styleMask)) {
        return contentRect;
    }
    return gOrigWinClassFrameRect(self, _cmd, contentRect, styleMask);
}

/* NSWindow instance methods */
static NSRect ATSwizWinInstContentRect(id self, SEL _cmd, NSRect frameRect)
{
    if (ATWindowHasFullSizeContent((NSWindow *)self)) {
        return frameRect;
    }
    return gOrigWinInstContentRect(self, _cmd, frameRect);
}

static NSRect ATSwizWinInstFrameRect(id self, SEL _cmd, NSRect contentRect)
{
    if (ATWindowHasFullSizeContent((NSWindow *)self)) {
        return contentRect;
    }
    return gOrigWinInstFrameRect(self, _cmd, contentRect);
}

static void ATSwizWinSetContentView(id self, SEL _cmd, NSView *view)
{
    gOrigWinSetContentView(self, _cmd, view);
    NSWindow *win = (NSWindow *)self;
    if (ATWindowHasFullSizeContent(win)) {
        ATLayoutFullSizeTitlebarButtons([[win contentView] superview]);
    }
    ATUpdateWindowShadowBacking(win);
}

static void ATSwizWinOrderWindow(id self, SEL _cmd, NSWindowOrderingMode place, NSInteger otherWin)
{
    NSWindow *win = (NSWindow *)self;
    if (place != NSWindowOut) {
        if (ATWindowHasFullSizeContent(win)) {
            ATLayoutFullSizeTitlebarButtons([[win contentView] superview]);
        }
        ATUpdateWindowShadowBacking(win);
    }
    gOrigWinOrderWindow(self, _cmd, place, otherWin);
    if (place != NSWindowOut) {
        if (ATWindowHasFullSizeContent(win)) {
            ATLayoutFullSizeTitlebarButtons([[win contentView] superview]);
        }
        if (ATWindowNeedsLayerShadowBacking(win)) {
            [win invalidateShadow];
        }
    }
}

static void ATSwizWinSetHasShadow(id self, SEL _cmd, BOOL hasShadow)
{
    gOrigWinSetHasShadow(self, _cmd, hasShadow);
    ATUpdateWindowShadowBacking((NSWindow *)self);
}

static void ATSwizWinSetOpaque(id self, SEL _cmd, BOOL isOpaque)
{
    gOrigWinSetOpaque(self, _cmd, isOpaque);
    ATUpdateWindowShadowBacking((NSWindow *)self);
}

static void ATSwizWinSetFrameDisplay(id self, SEL _cmd, NSRect frameRect, BOOL flag)
{
    gOrigWinSetFrameDisplay(self, _cmd, frameRect, flag);
    NSWindow *win = (NSWindow *)self;
    if (ATWindowHasFullSizeContent(win)) {
        ATLayoutFullSizeTitlebarButtons([[win contentView] superview]);
    }
    if (ATWindowNeedsLayerShadowBacking(win)) {
        ATUpdateWindowShadowBacking(win);
    }
}

static void ATSwizWinBecomeKey(id self, SEL _cmd)
{
    gOrigWinBecomeKey(self, _cmd);
    ATInvalidateFullSizeTrafficLightLayers((NSWindow *)self);
}

static void ATSwizWinResignKey(id self, SEL _cmd)
{
    gOrigWinResignKey(self, _cmd);
    ATInvalidateFullSizeTrafficLightLayers((NSWindow *)self);
}

static void ATSwizWinBecomeMain(id self, SEL _cmd)
{
    gOrigWinBecomeMain(self, _cmd);
    ATInvalidateFullSizeTrafficLightLayers((NSWindow *)self);
}

static void ATSwizWinResignMain(id self, SEL _cmd)
{
    gOrigWinResignMain(self, _cmd);
    ATInvalidateFullSizeTrafficLightLayers((NSWindow *)self);
}

/* NSThemeFrame class methods */
static NSRect ATSwizTFClassContentRect(id self, SEL _cmd, NSRect frameRect, NSUInteger styleMask)
{
    if (ATIsFullSizeStyleMask(styleMask)) {
        return frameRect;
    }
    return gOrigTFClassContentRect(self, _cmd, frameRect, styleMask);
}

static NSRect ATSwizTFClassFrameRect(id self, SEL _cmd, NSRect contentRect, NSUInteger styleMask)
{
    if (ATIsFullSizeStyleMask(styleMask)) {
        return contentRect;
    }
    return gOrigTFClassFrameRect(self, _cmd, contentRect, styleMask);
}

/* NSThemeFrame instance methods */
static NSRect ATSwizTFInstContentRectForFrame(id self, SEL _cmd, NSRect frameRect, NSUInteger styleMask)
{
    if (ATIsFullSizeStyleMask(styleMask)) {
        return frameRect;
    }
    return gOrigTFInstContentRectForFrame(self, _cmd, frameRect, styleMask);
}

static NSRect ATSwizTFInstFrameRectForContent(id self, SEL _cmd, NSRect contentRect, NSUInteger styleMask)
{
    if (ATIsFullSizeStyleMask(styleMask)) {
        return contentRect;
    }
    return gOrigTFInstFrameRectForContent(self, _cmd, contentRect, styleMask);
}

static NSRect ATSwizTFContentRect(id self, SEL _cmd)
{
    if (ATIsFullSizeStyleMask([(id)self styleMask])) {
        return [(NSView *)self bounds];
    }
    return gOrigTFContentRect(self, _cmd);
}

static NSRect ATSwizTFContentRectExclToolbar(id self, SEL _cmd)
{
    if (ATIsFullSizeStyleMask([(id)self styleMask])) {
        return [(NSView *)self bounds];
    }
    return gOrigTFContentRectExclToolbar(self, _cmd);
}

static NSRect ATSwizTFContentRectInclToolbar(id self, SEL _cmd)
{
    if (ATIsFullSizeStyleMask([(id)self styleMask])) {
        return [(NSView *)self bounds];
    }
    return gOrigTFContentRectInclToolbar(self, _cmd);
}

static NSPoint ATSwizTFCloseButtonOrigin(id self, SEL _cmd)
{
    NSView *tf = (NSView *)self;
    if (ATIsFullSizeStyleMask([(id)tf styleMask])) {
        CGFloat titlebarH = ATThemeFrameTitlebarHeight(tf);
        if (titlebarH < 22.0) {
            titlebarH = 22.0;
        }
        BOOL centerLights = ATThemeFrameShouldCenterTrafficLights(tf, titlebarH);
        NSButton *closeBtn = [[tf window] standardWindowButton:NSWindowCloseButton];
        CGFloat btnH = (closeBtn != nil && NSHeight([closeBtn frame]) > 0.0) ? NSHeight([closeBtn frame]) : 16.0;
        CGFloat y = centerLights
            ? floor(NSHeight([tf bounds]) - titlebarH * 0.5 - btnH * 0.5)
            : floor(NSHeight([tf bounds]) - 22.0 * 0.5 - btnH * 0.5);
        CGFloat x = (titlebarH > 28.0) ? 12.0 : 7.0;
        return NSMakePoint(x, y);
    }
    return gOrigTFCloseButtonOrigin(self, _cmd);
}

static void ATSwizTFTileTitlebar(id self, SEL _cmd, BOOL redisplay)
{
    gOrigTFTileTitlebar(self, _cmd, redisplay);
    ATLayoutFullSizeTitlebarButtons((NSView *)self);
}

static void ATSwizTFUpdateButtons(id self, SEL _cmd)
{
    gOrigTFUpdateButtons(self, _cmd);
    ATLayoutFullSizeTitlebarButtons((NSView *)self);
    ATInvalidateFullSizeTrafficLightLayers([(NSView *)self window]);
}

static void ATSwizTFUpdateButtonState(id self, SEL _cmd)
{
    gOrigTFUpdateButtonState(self, _cmd);
    ATInvalidateFullSizeTrafficLightLayers([(NSView *)self window]);
}

static void ATSwizTFSetMouseEnteredGroup(id self, SEL _cmd, BOOL group, BOOL entered)
{
    gOrigTFSetMouseEnteredGroup(self, _cmd, group, entered);
    ATInvalidateFullSizeTrafficLightLayers([(NSView *)self window]);
}

static void ATSwizTFSetFrameSize(id self, SEL _cmd, NSSize newSize)
{
    gOrigTFSetFrameSize(self, _cmd, newSize);
    ATLayoutFullSizeTitlebarButtons((NSView *)self);
}

static void ATSwizTFDrawTitleBar(id self, SEL _cmd, NSRect rect)
{
    NSWindow *win = [(NSView *)self window];
    if (win != nil && ([win titlebarAppearsTransparent] ||
                       (ATWindowHasFullSizeContent(win) && [win titleVisibility] == NSWindowTitleHidden))) {
        return;
    }
    gOrigTFDrawTitleBar(self, _cmd, rect);
}

static void ATSwizTFDrawTitleBarBG(id self, SEL _cmd, NSRect rect)
{
    NSWindow *win = [(NSView *)self window];
    if (win != nil && [win titlebarAppearsTransparent]) {
        return;
    }
    gOrigTFDrawTitleBarBG(self, _cmd, rect);
}

static void ATSwizTFDrawTitleString(id self, SEL _cmd, NSRect rect)
{
    NSWindow *win = [(NSView *)self window];
    if (win != nil && [win titleVisibility] == NSWindowTitleHidden) {
        return;
    }
    gOrigTFDrawTitleString(self, _cmd, rect);
}

static BOOL ATSwizTFNeedsTitlebarSep(id self, SEL _cmd)
{
    NSWindow *win = [(NSView *)self window];
    if (win != nil && [win titlebarAppearsTransparent]) {
        return NO;
    }
    return gOrigTFNeedsTitlebarSep(self, _cmd);
}

static void ATSwizzleInstance(Class cls, SEL sel, IMP replacement, IMP *outOrig)
{
    if (cls == Nil) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (m == NULL) return;
    /* Only replace directly on cls so we don't mutate unrelated superclasses if inherited */
    IMP prev = method_getImplementation(m);
    if (outOrig != NULL) *outOrig = prev;
    if (!class_addMethod(cls, sel, replacement, method_getTypeEncoding(m))) {
        method_setImplementation(m, replacement);
    }
}

static void ATSwizzleClass(Class cls, SEL sel, IMP replacement, IMP *outOrig)
{
    if (cls == Nil) return;
    Class meta = object_getClass(cls);
    Method m = class_getClassMethod(cls, sel);
    if (m == NULL || meta == Nil) return;
    IMP prev = method_getImplementation(m);
    if (outOrig != NULL) *outOrig = prev;
    if (!class_addMethod(meta, sel, replacement, method_getTypeEncoding(m))) {
        method_setImplementation(m, replacement);
    }
}

@implementation NSWindow (ATOSXFillinsFullSizeAndShadow)

+ (void)load
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class winCls = [NSWindow class];
        ATSwizzleClass(winCls, @selector(contentRectForFrameRect:styleMask:),
                       (IMP)ATSwizWinClassContentRect, (IMP *)&gOrigWinClassContentRect);
        ATSwizzleClass(winCls, @selector(frameRectForContentRect:styleMask:),
                       (IMP)ATSwizWinClassFrameRect, (IMP *)&gOrigWinClassFrameRect);
        ATSwizzleInstance(winCls, @selector(contentRectForFrameRect:),
                          (IMP)ATSwizWinInstContentRect, (IMP *)&gOrigWinInstContentRect);
        ATSwizzleInstance(winCls, @selector(frameRectForContentRect:),
                          (IMP)ATSwizWinInstFrameRect, (IMP *)&gOrigWinInstFrameRect);
        ATSwizzleInstance(winCls, @selector(setContentView:),
                          (IMP)ATSwizWinSetContentView, (IMP *)&gOrigWinSetContentView);
        ATSwizzleInstance(winCls, @selector(orderWindow:relativeTo:),
                          (IMP)ATSwizWinOrderWindow, (IMP *)&gOrigWinOrderWindow);
        ATSwizzleInstance(winCls, @selector(setHasShadow:),
                          (IMP)ATSwizWinSetHasShadow, (IMP *)&gOrigWinSetHasShadow);
        ATSwizzleInstance(winCls, @selector(setOpaque:),
                          (IMP)ATSwizWinSetOpaque, (IMP *)&gOrigWinSetOpaque);
        ATSwizzleInstance(winCls, @selector(setFrame:display:),
                          (IMP)ATSwizWinSetFrameDisplay, (IMP *)&gOrigWinSetFrameDisplay);
        ATSwizzleInstance(winCls, @selector(becomeKeyWindow),
                          (IMP)ATSwizWinBecomeKey, (IMP *)&gOrigWinBecomeKey);
        ATSwizzleInstance(winCls, @selector(resignKeyWindow),
                          (IMP)ATSwizWinResignKey, (IMP *)&gOrigWinResignKey);
        ATSwizzleInstance(winCls, @selector(becomeMainWindow),
                          (IMP)ATSwizWinBecomeMain, (IMP *)&gOrigWinBecomeMain);
        ATSwizzleInstance(winCls, @selector(resignMainWindow),
                          (IMP)ATSwizWinResignMain, (IMP *)&gOrigWinResignMain);

        Class tfCls = NSClassFromString(@"NSThemeFrame");
        if (tfCls != Nil) {
            ATSwizzleClass(tfCls, @selector(contentRectForFrameRect:styleMask:),
                           (IMP)ATSwizTFClassContentRect, (IMP *)&gOrigTFClassContentRect);
            ATSwizzleClass(tfCls, @selector(frameRectForContentRect:styleMask:),
                           (IMP)ATSwizTFClassFrameRect, (IMP *)&gOrigTFClassFrameRect);
            ATSwizzleInstance(tfCls, @selector(contentRectForFrameRect:styleMask:),
                              (IMP)ATSwizTFInstContentRectForFrame, (IMP *)&gOrigTFInstContentRectForFrame);
            ATSwizzleInstance(tfCls, @selector(frameRectForContentRect:styleMask:),
                              (IMP)ATSwizTFInstFrameRectForContent, (IMP *)&gOrigTFInstFrameRectForContent);
            ATSwizzleInstance(tfCls, @selector(contentRect),
                              (IMP)ATSwizTFContentRect, (IMP *)&gOrigTFContentRect);
            ATSwizzleInstance(tfCls, @selector(_contentRectExcludingToolbar),
                              (IMP)ATSwizTFContentRectExclToolbar, (IMP *)&gOrigTFContentRectExclToolbar);
            ATSwizzleInstance(tfCls, @selector(_contentRectIncludingToolbarAtHome),
                              (IMP)ATSwizTFContentRectInclToolbar, (IMP *)&gOrigTFContentRectInclToolbar);
            ATSwizzleInstance(tfCls, @selector(_closeButtonOrigin),
                              (IMP)ATSwizTFCloseButtonOrigin, (IMP *)&gOrigTFCloseButtonOrigin);
            ATSwizzleInstance(tfCls, @selector(_tileTitlebarAndRedisplay:),
                              (IMP)ATSwizTFTileTitlebar, (IMP *)&gOrigTFTileTitlebar);
            ATSwizzleInstance(tfCls, @selector(_updateButtons),
                              (IMP)ATSwizTFUpdateButtons, (IMP *)&gOrigTFUpdateButtons);
            ATSwizzleInstance(tfCls, @selector(_updateButtonState),
                              (IMP)ATSwizTFUpdateButtonState, (IMP *)&gOrigTFUpdateButtonState);
            ATSwizzleInstance(tfCls, @selector(_setMouseEnteredGroup:entered:),
                              (IMP)ATSwizTFSetMouseEnteredGroup, (IMP *)&gOrigTFSetMouseEnteredGroup);
            ATSwizzleInstance(tfCls, @selector(setFrameSize:),
                              (IMP)ATSwizTFSetFrameSize, (IMP *)&gOrigTFSetFrameSize);
            ATSwizzleInstance(tfCls, @selector(_drawTitleBar:),
                              (IMP)ATSwizTFDrawTitleBar, (IMP *)&gOrigTFDrawTitleBar);
            ATSwizzleInstance(tfCls, @selector(_drawTitleBarBackgroundInClipRect:),
                              (IMP)ATSwizTFDrawTitleBarBG, (IMP *)&gOrigTFDrawTitleBarBG);
            ATSwizzleInstance(tfCls, @selector(_drawTitleStringInClip:),
                              (IMP)ATSwizTFDrawTitleString, (IMP *)&gOrigTFDrawTitleString);
            ATSwizzleInstance(tfCls, @selector(_needsTitlebarSeparator),
                              (IMP)ATSwizTFNeedsTitlebarSep, (IMP *)&gOrigTFNeedsTitlebarSep);
        }
    });
}

- (void)ATUpdateFullSizeContentAndTitlebarChrome
{
    NSView *tf = [[self contentView] superview];
    if (ATWindowHasFullSizeContent(self)) {
        ATLayoutFullSizeTitlebarButtons(tf);
    }
    [tf setNeedsDisplay:YES];
}

- (void)ATUpdateLayerBackedWindowShadow
{
    ATUpdateWindowShadowBacking(self);
}

@end
