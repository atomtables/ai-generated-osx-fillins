#import <AppKit/AppKit.h>

@interface NSViewController (ATOSXFillins)
- (void)addChildViewController:(NSViewController *)childViewController;
- (void)removeChildViewController:(NSViewController *)childViewController;
- (void)insertChildViewController:(NSViewController *)childViewController atIndex:(NSInteger)index;
- (void)presentViewController:(NSViewController *)viewController;
- (void)dismissViewController:(NSViewController *)viewController;
- (IBAction)dismissController:(id)sender;
- (void)presentViewControllerInWidget:(NSViewController *)viewController;
@end

@interface NSWindow (ATOSXFillins)
+ (instancetype)windowWithContentViewController:(NSViewController *)contentViewController;
- (void)setContentViewController:(NSViewController *)contentViewController;
- (NSViewController *)contentViewController;
@end

@interface NSWindowController (ATOSXFillins)
- (IBAction)dismissController:(id)sender;
@end
