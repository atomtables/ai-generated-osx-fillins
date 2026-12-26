#import "ATNSAppKitMoreCompatibility.h"

#import <objc/runtime.h>

static char ATNSTitlebarControllersKey;

@implementation NSWorkspace (ATOSXFillins)
- (NSRunningApplication *)openURL:(NSURL *)url
                          options:(NSWorkspaceLaunchOptions)options
                    configuration:(NSDictionary *)configuration
                           error:(NSError **)error
{
    if (url == nil) {
        if (error != NULL) *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                                        code:NSFileNoSuchFileError
                                                    userInfo:nil];
        return nil;
    }
    if ([self openURL:url]) {
        return [NSRunningApplication currentApplication];
    }
    return nil;
}
- (NSRunningApplication *)openURLs:(NSArray *)urls
              withApplicationAtURL:(NSURL *)applicationURL
                           options:(NSWorkspaceLaunchOptions)options
                     configuration:(NSDictionary *)configuration
                            error:(NSError **)error
{
    BOOL launched = [self openURLs:urls
            withAppBundleIdentifier:nil
                           options:options
                            additionalEventParamDescriptor:nil
                                         launchIdentifiers:nil];
    if (!launched && applicationURL != nil) {
        launched = [self launchApplication:[applicationURL path]];
    }
    if (!launched) return nil;
    return [NSRunningApplication currentApplication];
}
@end

@implementation NSWindow (ATOSXFillinsTitlebar)
- (NSMutableArray *)ATTitlebarControllers
{
    NSMutableArray *controllers = objc_getAssociatedObject(self, &ATNSTitlebarControllersKey);
    if (controllers == nil) {
        controllers = [NSMutableArray array];
        objc_setAssociatedObject(self, &ATNSTitlebarControllersKey,
                                 controllers, OBJC_ASSOCIATION_RETAIN);
    }
    return controllers;
}
- (void)addTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)controller
{
    if (controller != nil) [[self ATTitlebarControllers] addObject:controller];
}
- (void)insertTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)controller atIndex:(NSInteger)index
{
    if (controller == nil) return;
    NSMutableArray *controllers = [self ATTitlebarControllers];
    if (index < 0) index = 0;
    if (index > (NSInteger)[controllers count]) index = [controllers count];
    [controllers insertObject:controller atIndex:index];
}
- (void)removeTitlebarAccessoryViewControllerAtIndex:(NSInteger)index
{
    NSMutableArray *controllers = [self ATTitlebarControllers];
    if (index >= 0 && index < (NSInteger)[controllers count]) {
        [controllers removeObjectAtIndex:index];
    }
}
@end

@implementation NSTabViewItem (ATOSXFillins)
+ (instancetype)tabViewItemWithViewController:(NSViewController *)viewController
{
    NSTabViewItem *item = [[NSTabViewItem alloc] init];
    [item setView:viewController.view];
    return item;
}
@end

@implementation NSOutlineView (ATOSXFillins)
- (NSInteger)numberOfChildrenOfItem:(id)item
{
    id<NSOutlineViewDataSource> source = [self dataSource];
    if ([source respondsToSelector:@selector(outlineView:numberOfChildrenOfItem:)]) {
        return [source outlineView:self numberOfChildrenOfItem:item];
    }
    return 0;
}
- (id)child:(NSInteger)index ofItem:(id)item
{
    id<NSOutlineViewDataSource> source = [self dataSource];
    if ([source respondsToSelector:@selector(outlineView:child:ofItem:)]) {
        return [source outlineView:self child:index ofItem:item];
    }
    return nil;
}
@end
