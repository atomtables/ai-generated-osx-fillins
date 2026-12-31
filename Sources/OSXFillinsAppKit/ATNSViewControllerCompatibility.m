#import "ATNSViewControllerCompatibility.h"

#import "ATNSWindowFullSizeAndShadowCompatibility.h"
#import "ATRuntimeSupport.h"
#import <objc/runtime.h>

static char ATVCChildrenKey;
static char ATVCParentKey;
static char ATVCPresentedKey;
static char ATVCPresentingKey;
static char ATVCPresentationWindowKey;
static char ATVCPresentationPopoverKey;
static char ATVCPresentationAnimatorKey;
static char ATVCPreferredContentSizeKey;
static char ATVCViewLoadedKey;
static char ATVCIsLoadingViewKey;
static char ATWindowViewControllerKey;
static char ATWindowTitleVisibilityKey;
static char ATWindowTitlebarTransparentKey;
static char ATWindowControllerVCKey;

@implementation NSViewController (ATOSXFillins)

+ (void)load
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (ATIsRunningPreYosemite()) {
            ATSwizzleInstanceMethod(self, @selector(view), @selector(ATOSXFillins_view));
            ATSwizzleInstanceMethod(self, @selector(setView:), @selector(ATOSXFillins_setView:));
        }
    });
}

- (NSView *)ATOSXFillins_view
{
    BOOL wasLoaded = [self isViewLoaded];
    BOOL isLoading = [objc_getAssociatedObject(self, &ATVCIsLoadingViewKey) boolValue];
    if (!wasLoaded && !isLoading) {
        objc_setAssociatedObject(self, &ATVCIsLoadingViewKey, @YES, OBJC_ASSOCIATION_RETAIN);
    }

    NSView *v = [self ATOSXFillins_view];

    if (!wasLoaded && !isLoading) {
        objc_setAssociatedObject(self, &ATVCIsLoadingViewKey, nil, OBJC_ASSOCIATION_RETAIN);
        if (v != nil && ![self isViewLoaded]) {
            objc_setAssociatedObject(self, &ATVCViewLoadedKey, @YES, OBJC_ASSOCIATION_RETAIN);
            [self viewDidLoad];
        }
    }
    return v;
}

- (void)ATOSXFillins_setView:(NSView *)newView
{
    [self ATOSXFillins_setView:newView];
    BOOL isLoading = [objc_getAssociatedObject(self, &ATVCIsLoadingViewKey) boolValue];
    if (newView == nil) {
        objc_setAssociatedObject(self, &ATVCViewLoadedKey, nil, OBJC_ASSOCIATION_RETAIN);
    } else if (!isLoading) {
        objc_setAssociatedObject(self, &ATVCViewLoadedKey, @YES, OBJC_ASSOCIATION_RETAIN);
    }
}

- (BOOL)isViewLoaded
{
    NSNumber *loaded = objc_getAssociatedObject(self, &ATVCViewLoadedKey);
    return loaded != nil && [loaded boolValue];
}

- (NSSize)preferredContentSize
{
    NSValue *val = objc_getAssociatedObject(self, &ATVCPreferredContentSizeKey);
    return val != nil ? [val sizeValue] : NSZeroSize;
}

- (void)setPreferredContentSize:(NSSize)preferredContentSize
{
    objc_setAssociatedObject(self,
                             &ATVCPreferredContentSizeKey,
                             [NSValue valueWithSize:preferredContentSize],
                             OBJC_ASSOCIATION_RETAIN);
    [[self parentViewController] preferredContentSizeDidChangeForViewController:self];
}

- (NSViewController *)parentViewController
{
    return objc_getAssociatedObject(self, &ATVCParentKey);
}

- (NSMutableArray *)ATMutableChildren
{
    NSMutableArray *children = objc_getAssociatedObject(self, &ATVCChildrenKey);
    if (children == nil) {
        children = [NSMutableArray array];
        objc_setAssociatedObject(self, &ATVCChildrenKey, children, OBJC_ASSOCIATION_RETAIN);
    }
    return children;
}

- (NSArray *)childViewControllers
{
    NSArray *children = objc_getAssociatedObject(self, &ATVCChildrenKey);
    return children != nil ? [children copy] : @[];
}

- (void)setChildViewControllers:(NSArray *)childViewControllers
{
    NSMutableArray *existing = [self ATMutableChildren];
    for (NSViewController *child in [existing copy]) {
        [child removeFromParentViewController];
    }
    for (NSViewController *child in childViewControllers) {
        [self addChildViewController:child];
    }
}

- (NSMutableArray *)ATMutablePresented
{
    NSMutableArray *presented = objc_getAssociatedObject(self, &ATVCPresentedKey);
    if (presented == nil) {
        presented = [NSMutableArray array];
        objc_setAssociatedObject(self, &ATVCPresentedKey, presented, OBJC_ASSOCIATION_RETAIN);
    }
    return presented;
}

- (NSArray *)presentedViewControllers
{
    NSArray *presented = objc_getAssociatedObject(self, &ATVCPresentedKey);
    return presented != nil ? [presented copy] : @[];
}

- (NSViewController *)presentingViewController
{
    return objc_getAssociatedObject(self, &ATVCPresentingKey);
}

- (NSStoryboard *)storyboard
{
    return objc_getAssociatedObject(self, "ATVCStoryboardKey");
}

- (void)viewDidLoad
{
    objc_setAssociatedObject(self, &ATVCViewLoadedKey, @YES, OBJC_ASSOCIATION_RETAIN);
}

- (void)viewWillAppear {}
- (void)viewDidAppear {}
- (void)viewWillDisappear {}
- (void)viewDidDisappear {}
- (void)updateViewConstraints {}
- (void)viewWillLayout {}
- (void)viewDidLayout {}

- (void)addChildViewController:(NSViewController *)childViewController
{
    if (childViewController == nil) {
        return;
    }
    [self insertChildViewController:childViewController atIndex:(NSInteger)[[self ATMutableChildren] count]];
}

- (void)insertChildViewController:(NSViewController *)childViewController atIndex:(NSInteger)index
{
    if (childViewController == nil) {
        return;
    }
    if ([childViewController parentViewController] != nil) {
        [childViewController removeFromParentViewController];
    }
    NSMutableArray *children = [self ATMutableChildren];
    NSInteger clamped = index;
    if (clamped < 0) clamped = 0;
    if (clamped > (NSInteger)[children count]) clamped = (NSInteger)[children count];
    [children insertObject:childViewController atIndex:(NSUInteger)clamped];
    objc_setAssociatedObject(childViewController, &ATVCParentKey, self, OBJC_ASSOCIATION_ASSIGN);
}

- (void)removeChildViewControllerAtIndex:(NSInteger)index
{
    NSMutableArray *children = objc_getAssociatedObject(self, &ATVCChildrenKey);
    if (children == nil || index < 0 || index >= (NSInteger)[children count]) {
        return;
    }
    NSViewController *child = children[(NSUInteger)index];
    objc_setAssociatedObject(child, &ATVCParentKey, nil, OBJC_ASSOCIATION_ASSIGN);
    [children removeObjectAtIndex:(NSUInteger)index];
}

- (void)removeFromParentViewController
{
    NSViewController *parent = [self parentViewController];
    if (parent == nil) {
        return;
    }
    NSMutableArray *children = objc_getAssociatedObject(parent, &ATVCChildrenKey);
    NSUInteger index = [children indexOfObjectIdenticalTo:self];
    if (index != NSNotFound) {
        [parent removeChildViewControllerAtIndex:(NSInteger)index];
    }
}

- (void)preferredContentSizeDidChangeForViewController:(NSViewController *)viewController
{
    (void)viewController;
}

- (void)viewWillTransitionToSize:(NSSize)newSize
{
    (void)newSize;
}

- (void)presentViewController:(NSViewController *)viewController
                     animator:(id<NSViewControllerPresentationAnimator>)animator
{
    if (viewController == nil) {
        return;
    }
    [[self ATMutablePresented] addObject:viewController];
    objc_setAssociatedObject(viewController, &ATVCPresentingKey, self, OBJC_ASSOCIATION_ASSIGN);
    if (animator != nil) {
        objc_setAssociatedObject(viewController, &ATVCPresentationAnimatorKey, animator, OBJC_ASSOCIATION_RETAIN);
        [animator animatePresentationOfViewController:viewController fromViewController:self];
    } else {
        [viewController viewWillAppear];
        [[self view] addSubview:[viewController view] positioned:NSWindowAbove relativeTo:nil];
        [viewController viewDidAppear];
    }
}

- (void)presentViewControllerAsSheet:(NSViewController *)viewController
{
    if (viewController == nil) {
        return;
    }
    NSWindow *sheetWindow = [NSWindow windowWithContentViewController:viewController];
    [[self ATMutablePresented] addObject:viewController];
    objc_setAssociatedObject(viewController, &ATVCPresentingKey, self, OBJC_ASSOCIATION_ASSIGN);
    objc_setAssociatedObject(viewController, &ATVCPresentationWindowKey, sheetWindow, OBJC_ASSOCIATION_RETAIN);

    NSWindow *hostWindow = [[self view] window];
    [viewController viewWillAppear];
    if (hostWindow != nil) {
        [hostWindow beginSheet:sheetWindow completionHandler:^(__unused NSModalResponse returnCode) {
            [viewController viewDidDisappear];
        }];
    } else {
        [sheetWindow makeKeyAndOrderFront:nil];
    }
    [viewController viewDidAppear];
}

- (void)presentViewControllerAsModalWindow:(NSViewController *)viewController
{
    if (viewController == nil) {
        return;
    }
    NSWindow *modalWindow = [NSWindow windowWithContentViewController:viewController];
    [[self ATMutablePresented] addObject:viewController];
    objc_setAssociatedObject(viewController, &ATVCPresentingKey, self, OBJC_ASSOCIATION_ASSIGN);
    objc_setAssociatedObject(viewController, &ATVCPresentationWindowKey, modalWindow, OBJC_ASSOCIATION_RETAIN);

    [viewController viewWillAppear];
    [modalWindow center];
    [modalWindow makeKeyAndOrderFront:nil];
    [viewController viewDidAppear];
}

- (void)presentViewController:(NSViewController *)viewController
      asPopoverRelativeToRect:(NSRect)positioningRect
                       ofView:(NSView *)positioningView
                preferredEdge:(NSRectEdge)preferredEdge
                     behavior:(NSPopoverBehavior)behavior
{
    if (viewController == nil || positioningView == nil) {
        return;
    }
    NSPopover *popover = [[NSPopover alloc] init];
    [popover setContentViewController:viewController];
    [popover setBehavior:behavior];
    [[self ATMutablePresented] addObject:viewController];
    objc_setAssociatedObject(viewController, &ATVCPresentingKey, self, OBJC_ASSOCIATION_ASSIGN);
    objc_setAssociatedObject(viewController, &ATVCPresentationPopoverKey, popover, OBJC_ASSOCIATION_RETAIN);

    [viewController viewWillAppear];
    [popover showRelativeToRect:positioningRect ofView:positioningView preferredEdge:preferredEdge];
    [viewController viewDidAppear];
}

- (void)transitionFromViewController:(NSViewController *)fromViewController
                    toViewController:(NSViewController *)toViewController
                             options:(NSViewControllerTransitionOptions)options
                   completionHandler:(void (^)(void))completion
{
    NSView *container = [self view];
    if (fromViewController == nil || toViewController == nil || container == nil) {
        if (completion != nil) completion();
        return;
    }

    NSView *fromView = [fromViewController view];
    NSView *toView = [toViewController view];
    [toView setFrame:[fromView frame]];

    [fromViewController viewWillDisappear];
    [toViewController viewWillAppear];

    if ((options & NSViewControllerTransitionCrossfade) != 0) {
        [toView setAlphaValue:0.0];
        [container addSubview:toView positioned:NSWindowAbove relativeTo:fromView];
        [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
            [context setDuration:0.25];
            [[toView animator] setAlphaValue:1.0];
            [[fromView animator] setAlphaValue:0.0];
        } completionHandler:^{
            [fromView removeFromSuperview];
            [fromView setAlphaValue:1.0];
            [fromViewController viewDidDisappear];
            [toViewController viewDidAppear];
            if (completion != nil) completion();
        }];
    } else {
        [container addSubview:toView positioned:NSWindowAbove relativeTo:fromView];
        [fromView removeFromSuperview];
        [fromViewController viewDidDisappear];
        [toViewController viewDidAppear];
        if (completion != nil) completion();
    }
}

- (void)dismissViewController:(NSViewController *)viewController
{
    if (viewController == nil) {
        return;
    }
    NSMutableArray *presented = objc_getAssociatedObject(self, &ATVCPresentedKey);
    [presented removeObjectIdenticalTo:viewController];

    id<NSViewControllerPresentationAnimator> animator =
        objc_getAssociatedObject(viewController, &ATVCPresentationAnimatorKey);
    NSPopover *popover = objc_getAssociatedObject(viewController, &ATVCPresentationPopoverKey);
    NSWindow *window = objc_getAssociatedObject(viewController, &ATVCPresentationWindowKey);

    if (animator != nil) {
        [animator animateDismissalOfViewController:viewController fromViewController:self];
    } else if (popover != nil) {
        [viewController viewWillDisappear];
        [popover close];
        [viewController viewDidDisappear];
    } else if (window != nil) {
        [viewController viewWillDisappear];
        NSWindow *sheetParent = [window sheetParent];
        if (sheetParent != nil) {
            [sheetParent endSheet:window];
        } else {
            [window close];
            [viewController viewDidDisappear];
        }
    } else {
        [viewController viewWillDisappear];
        [[viewController view] removeFromSuperview];
        [viewController viewDidDisappear];
    }

    objc_setAssociatedObject(viewController, &ATVCPresentationAnimatorKey, nil, OBJC_ASSOCIATION_RETAIN);
    objc_setAssociatedObject(viewController, &ATVCPresentationPopoverKey, nil, OBJC_ASSOCIATION_RETAIN);
    objc_setAssociatedObject(viewController, &ATVCPresentationWindowKey, nil, OBJC_ASSOCIATION_RETAIN);
    objc_setAssociatedObject(viewController, &ATVCPresentingKey, nil, OBJC_ASSOCIATION_ASSIGN);
}

- (IBAction)dismissController:(id)sender
{
    (void)sender;
    NSViewController *presenter = [self presentingViewController];
    if (presenter != nil) {
        [presenter dismissViewController:self];
    } else {
        [[[self view] window] close];
    }
}

@end

@implementation NSWindow (ATOSXFillins)

+ (instancetype)windowWithContentViewController:(NSViewController *)contentViewController
{
    NSSize contentSize = NSMakeSize(480.0, 270.0);
    if (contentViewController != nil) {
        NSSize vcPreferred = [contentViewController preferredContentSize];
        NSRect vcFrame = [[contentViewController view] frame];
        if (vcPreferred.width > 0.0 && vcPreferred.height > 0.0) {
            contentSize = vcPreferred;
        } else if (vcFrame.size.width > 0.0 && vcFrame.size.height > 0.0) {
            contentSize = vcFrame.size;
        }
    }

    NSUInteger styleMask = NSTitledWindowMask |
                           NSClosableWindowMask |
                           NSMiniaturizableWindowMask |
                           NSResizableWindowMask;
    NSWindow *window = [[self alloc] initWithContentRect:NSMakeRect(0.0, 0.0, contentSize.width, contentSize.height)
                                               styleMask:styleMask
                                                 backing:NSBackingStoreBuffered
                                                   defer:NO];
    [window setReleasedWhenClosed:NO];
    [window setContentViewController:contentViewController];
    return window;
}

- (void)setContentViewController:(NSViewController *)contentViewController
{
    NSViewController *previous = objc_getAssociatedObject(self, &ATWindowViewControllerKey);
    if (previous == contentViewController) {
        return;
    }
    if (previous != nil) {
        [previous viewWillDisappear];
        [self unbind:NSTitleBinding];
    }
    objc_setAssociatedObject(self,
                             &ATWindowViewControllerKey,
                             contentViewController,
                             OBJC_ASSOCIATION_RETAIN);
    if (contentViewController != nil) {
        NSView *contentView = [contentViewController view];
        [contentViewController viewWillAppear];
        [self setContentView:contentView];
        if ([contentView isKindOfClass:[NSSplitView class]]) {
            [(NSSplitView *)contentView adjustSubviews];
        }
        if ([contentViewController title] != nil) {
            [self setTitle:[contentViewController title]];
            [self bind:NSTitleBinding toObject:contentViewController withKeyPath:@"title" options:nil];
        }
        SEL reattachSel = @selector(ATReattachTitlebarAccessoryViewControllers);
        if ([self respondsToSelector:reattachSel]) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
            [self performSelector:reattachSel];
#pragma clang diagnostic pop
        }
        [contentViewController viewDidAppear];
    }
    if (previous != nil) {
        [previous viewDidDisappear];
    }
}

- (NSViewController *)contentViewController
{
    return objc_getAssociatedObject(self, &ATWindowViewControllerKey);
}

- (NSWindowTitleVisibility)titleVisibility
{
    NSNumber *value = objc_getAssociatedObject(self, &ATWindowTitleVisibilityKey);
    return value != nil ? (NSWindowTitleVisibility)[value integerValue] : NSWindowTitleVisible;
}

- (void)setTitleVisibility:(NSWindowTitleVisibility)titleVisibility
{
    objc_setAssociatedObject(self, &ATWindowTitleVisibilityKey, @(titleVisibility), OBJC_ASSOCIATION_RETAIN);
    [self ATUpdateFullSizeContentAndTitlebarChrome];
}

- (BOOL)titlebarAppearsTransparent
{
    NSNumber *value = objc_getAssociatedObject(self, &ATWindowTitlebarTransparentKey);
    return value != nil ? [value boolValue] : NO;
}

- (void)setTitlebarAppearsTransparent:(BOOL)titlebarAppearsTransparent
{
    objc_setAssociatedObject(self, &ATWindowTitlebarTransparentKey, @(titlebarAppearsTransparent), OBJC_ASSOCIATION_RETAIN);
    [self ATUpdateFullSizeContentAndTitlebarChrome];
}

- (NSRect)contentLayoutRect
{
    NSView *content = [self contentView];
    if (content == nil) {
        return NSZeroRect;
    }
    NSRect bounds = [content bounds];
    if (([self styleMask] & NSFullSizeContentViewWindowMask) != 0) {
        NSView *tf = [content superview];
        CGFloat titlebarH = 22.0;
        if (tf != nil && [tf respondsToSelector:NSSelectorFromString(@"_titlebarHeight")]) {
            typedef CGFloat (*ATTitlebarHeightIMP)(id, SEL);
            SEL sel = NSSelectorFromString(@"_titlebarHeight");
            ATTitlebarHeightIMP imp = (ATTitlebarHeightIMP)[tf methodForSelector:sel];
            if (imp != NULL) {
                CGFloat h = imp(tf, sel);
                if (h >= 0.0) {
                    titlebarH = h;
                }
            }
        }
        if (titlebarH > 0.0 && bounds.size.height > titlebarH) {
            bounds.size.height -= titlebarH;
        }
    }
    return bounds;
}

- (void)trackEventsMatchingMask:(NSEventMask)mask
                        timeout:(NSTimeInterval)timeout
                           mode:(NSString *)mode
                        handler:(void (^)(NSEvent *event, BOOL *stop))trackingHandler
{
    if (trackingHandler == nil) {
        return;
    }
    NSDate *expiration = (timeout >= 0.0)
        ? [NSDate dateWithTimeIntervalSinceNow:timeout]
        : [NSDate distantFuture];
    NSString *effectiveMode = mode ?: NSEventTrackingRunLoopMode;
    BOOL stop = NO;

    while (!stop) {
        NSEvent *event = [self nextEventMatchingMask:mask
                                           untilDate:expiration
                                              inMode:effectiveMode
                                             dequeue:YES];
        trackingHandler(event, &stop);
        if (event == nil) {
            break;
        }
    }
}

@end

@implementation NSWindowController (ATOSXFillins)

- (NSViewController *)contentViewController
{
    NSViewController *vc = objc_getAssociatedObject(self, &ATWindowControllerVCKey);
    if (vc != nil) {
        return vc;
    }
    return [[self window] contentViewController];
}

- (void)setContentViewController:(NSViewController *)contentViewController
{
    objc_setAssociatedObject(self, &ATWindowControllerVCKey, contentViewController, OBJC_ASSOCIATION_RETAIN);
    if ([self isWindowLoaded]) {
        [[self window] setContentViewController:contentViewController];
    }
}

- (NSStoryboard *)storyboard
{
    return objc_getAssociatedObject(self, "ATWCStoryboardKey");
}

- (IBAction)dismissController:(id)sender
{
    (void)sender;
    NSWindow *window = [self window];
    NSWindow *sheetParent = [window sheetParent];
    if (sheetParent != nil) {
        [sheetParent endSheet:window];
    } else {
        [self close];
    }
}

@end
