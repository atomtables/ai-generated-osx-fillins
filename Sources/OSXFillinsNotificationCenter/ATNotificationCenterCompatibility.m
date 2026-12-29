#import "ATNotificationCenterCompatibility.h"

/* Notification Center Today Widgets require the 10.10 PlugInKit host daemon.
 * These classes provide safe link-time compatibility on OS X 10.9. */

@implementation NCWidgetController

+ (instancetype)widgetController
{
    static NCWidgetController *shared = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[self alloc] init];
    });
    return shared;
}

+ (instancetype)defaultWidgetController
{
    return [self widgetController];
}

- (void)setHasContent:(BOOL)flag forWidgetWithBundleIdentifier:(NSString *)bundleID
{
    (void)flag;
    (void)bundleID;
}

@end

@implementation NCWidgetListViewController

- (NSViewController *)viewControllerAtRow:(NSUInteger)row makeIfNecessary:(BOOL)makeIfNecesary
{
    (void)row;
    (void)makeIfNecesary;
    return nil;
}

- (NSUInteger)rowForViewController:(NSViewController *)viewController
{
    (void)viewController;
    return NSNotFound;
}

@end

@implementation NCWidgetSearchViewController
@end
