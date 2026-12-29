#import <AppKit/AppKit.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSWindowTitleVisibility) {
    NSWindowTitleVisible = 0,
    NSWindowTitleHidden  = 1,
};

typedef NS_OPTIONS(NSUInteger, NSViewControllerTransitionOptions) {
    NSViewControllerTransitionNone               = 0x0,
    NSViewControllerTransitionCrossfade          = 0x1,
    NSViewControllerTransitionSlideUp            = 0x10,
    NSViewControllerTransitionSlideDown          = 0x20,
    NSViewControllerTransitionSlideLeft          = 0x40,
    NSViewControllerTransitionSlideRight         = 0x80,
    NSViewControllerTransitionSlideForward       = 0x140,
    NSViewControllerTransitionSlideBackward      = 0x180,
    NSViewControllerTransitionAllowUserInteraction = 0x1000,
};

static const NSUInteger NSFullSizeContentViewWindowMask = (1UL << 15);
#endif

@class NSStoryboard;

@protocol NSViewControllerPresentationAnimator <NSObject>
- (void)animatePresentationOfViewController:(NSViewController *)viewController
                         fromViewController:(NSViewController *)fromViewController;
- (void)animateDismissalOfViewController:(NSViewController *)viewController
                      fromViewController:(NSViewController *)fromViewController;
@end

@interface NSViewController (ATOSXFillins)
@property (readonly, getter=isViewLoaded) BOOL viewLoaded;
@property NSSize preferredContentSize;
@property (readonly) NSViewController *parentViewController;
@property (copy) NSArray *childViewControllers;
@property (readonly) NSArray *presentedViewControllers;
@property (readonly) NSViewController *presentingViewController;
@property (readonly) NSStoryboard *storyboard;

- (void)viewDidLoad;
- (void)viewWillAppear;
- (void)viewDidAppear;
- (void)viewWillDisappear;
- (void)viewDidDisappear;
- (void)updateViewConstraints;
- (void)viewWillLayout;
- (void)viewDidLayout;

- (void)addChildViewController:(NSViewController *)childViewController;
- (void)insertChildViewController:(NSViewController *)childViewController atIndex:(NSInteger)index;
- (void)removeChildViewControllerAtIndex:(NSInteger)index;
- (void)removeFromParentViewController;

- (void)preferredContentSizeDidChangeForViewController:(NSViewController *)viewController;
- (void)viewWillTransitionToSize:(NSSize)newSize;

- (void)presentViewController:(NSViewController *)viewController
                     animator:(id<NSViewControllerPresentationAnimator>)animator;
- (void)presentViewControllerAsSheet:(NSViewController *)viewController;
- (void)presentViewControllerAsModalWindow:(NSViewController *)viewController;
- (void)presentViewController:(NSViewController *)viewController
      asPopoverRelativeToRect:(NSRect)positioningRect
                       ofView:(NSView *)positioningView
                preferredEdge:(NSRectEdge)preferredEdge
                     behavior:(NSPopoverBehavior)behavior;
- (void)transitionFromViewController:(NSViewController *)fromViewController
                    toViewController:(NSViewController *)toViewController
                             options:(NSViewControllerTransitionOptions)options
                   completionHandler:(void (^)(void))completion;
- (void)dismissViewController:(NSViewController *)viewController;
- (IBAction)dismissController:(id)sender;
@end

@interface NSWindow (ATOSXFillins)
+ (instancetype)windowWithContentViewController:(NSViewController *)contentViewController;
@property (strong) NSViewController *contentViewController;
@property NSWindowTitleVisibility titleVisibility;
@property BOOL titlebarAppearsTransparent;
@property (readonly) NSRect contentLayoutRect;
- (void)trackEventsMatchingMask:(NSEventMask)mask
                        timeout:(NSTimeInterval)timeout
                           mode:(NSString *)mode
                        handler:(void (^)(NSEvent *event, BOOL *stop))trackingHandler;
@end

@interface NSWindowController (ATOSXFillins)
@property (strong) NSViewController *contentViewController;
@property (readonly) NSStoryboard *storyboard;
- (IBAction)dismissController:(id)sender;
@end
