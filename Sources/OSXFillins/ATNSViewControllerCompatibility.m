#import "ATNSViewControllerCompatibility.h"

#import <objc/runtime.h>

static char ATNSViewControllerChildrenKey;
static char ATNSViewControllerParentKey;
static char ATNSViewControllerPresentedKey;
static char ATNSWindowViewControllerKey;

@implementation NSViewController (ATOSXFillins)
- (NSMutableArray *)ATChildren
{
    NSMutableArray *children = objc_getAssociatedObject(self, &ATNSViewControllerChildrenKey);
    if (children == nil) {
        children = [NSMutableArray array];
        objc_setAssociatedObject(self, &ATNSViewControllerChildrenKey,
                                 children, OBJC_ASSOCIATION_RETAIN);
    }
    return children;
}
- (void)addChildViewController:(NSViewController *)childViewController
{
    if (childViewController == nil) return;
    NSMutableArray *children = [self ATChildren];
    if (![children containsObject:childViewController]) [children addObject:childViewController];
    objc_setAssociatedObject(childViewController, &ATNSViewControllerParentKey,
                             self, OBJC_ASSOCIATION_ASSIGN);
    [self.view addSubview:childViewController.view];
}
- (void)removeChildViewController:(NSViewController *)childViewController
{
    [[self ATChildren] removeObject:childViewController];
    objc_setAssociatedObject(childViewController, &ATNSViewControllerParentKey,
                             nil, OBJC_ASSOCIATION_ASSIGN);
    [childViewController.view removeFromSuperview];
}
- (void)insertChildViewController:(NSViewController *)childViewController atIndex:(NSInteger)index
{
    if (childViewController == nil) return;
    NSMutableArray *children = [self ATChildren];
    if (index < 0) index = 0;
    if (index > (NSInteger)[children count]) index = [children count];
    [children insertObject:childViewController atIndex:index];
    objc_setAssociatedObject(childViewController, &ATNSViewControllerParentKey,
                             self, OBJC_ASSOCIATION_ASSIGN);
    [self.view addSubview:childViewController.view positioned:NSWindowBelow relativeTo:nil];
}
- (void)presentViewController:(NSViewController *)viewController
{
    if (viewController == nil) return;
    objc_setAssociatedObject(self, &ATNSViewControllerPresentedKey,
                             viewController, OBJC_ASSOCIATION_RETAIN);
    [self.view addSubview:viewController.view positioned:NSWindowAbove relativeTo:nil];
}
- (void)dismissViewController:(NSViewController *)viewController
{
    NSViewController *presented = objc_getAssociatedObject(self, &ATNSViewControllerPresentedKey);
    if (presented == viewController) {
        objc_setAssociatedObject(self, &ATNSViewControllerPresentedKey,
                                 nil, OBJC_ASSOCIATION_RETAIN);
    }
    [viewController.view removeFromSuperview];
}
- (IBAction)dismissController:(id)sender
{
    [self dismissViewController:self];
}
- (void)presentViewControllerInWidget:(NSViewController *)viewController
{
    if (viewController == nil) return;
    [self.view addSubview:viewController.view positioned:NSWindowAbove relativeTo:nil];
}
@end

@implementation NSWindow (ATOSXFillins)
+ (instancetype)windowWithContentViewController:(NSViewController *)contentViewController
{
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 480, 270)
                                                   styleMask:NSTitledWindowMask
                                                     backing:NSBackingStoreBuffered
                                                       defer:NO];
    [window setContentViewController:contentViewController];
    return window;
}
- (void)setContentViewController:(NSViewController *)contentViewController
{
    objc_setAssociatedObject(self, &ATNSWindowViewControllerKey,
                             contentViewController, OBJC_ASSOCIATION_RETAIN);
    if (contentViewController != nil) {
        [self setContentView:contentViewController.view];
        [self setTitle:[contentViewController title]];
    }
}
- (NSViewController *)contentViewController
{
    return objc_getAssociatedObject(self, &ATNSWindowViewControllerKey);
}
@end

@implementation NSWindowController (ATOSXFillins)
- (IBAction)dismissController:(id)sender
{
    [self close];
}
@end
