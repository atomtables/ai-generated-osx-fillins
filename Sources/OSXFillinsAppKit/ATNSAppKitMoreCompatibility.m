#import "ATNSAppKitMoreCompatibility.h"

#import <objc/runtime.h>

NSString * const NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification =
    @"NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification";

static char ATNSTabViewItemImageKey;
static char ATNSTabViewItemViewControllerKey;

@implementation NSWorkspace (ATOSXFillins)

- (NSRunningApplication *)openURL:(NSURL *)url
                          options:(NSWorkspaceLaunchOptions)options
                    configuration:(NSDictionary *)configuration
                            error:(NSError **)error
{
    if (url == nil) {
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFileNoSuchFileError
                                     userInfo:@{ NSLocalizedDescriptionKey : @"URL must not be nil." }];
        }
        return nil;
    }

    NSURL *appURL = [self URLForApplicationToOpenURL:url];
    if (appURL != nil) {
        return [self openURLs:@[ url ]
         withApplicationAtURL:appURL
                      options:options
                configuration:configuration
                        error:error];
    }

    if ([self openURL:url]) {
        return nil;
    }
    if (error != NULL) {
        *error = [NSError errorWithDomain:NSOSStatusErrorDomain
                                     code:kLSApplicationNotFoundErr
                                 userInfo:@{ NSLocalizedDescriptionKey : @"No application found to open URL." }];
    }
    return nil;
}

- (NSRunningApplication *)openURLs:(NSArray *)urls
              withApplicationAtURL:(NSURL *)applicationURL
                           options:(NSWorkspaceLaunchOptions)options
                     configuration:(NSDictionary *)configuration
                             error:(NSError **)error
{
    if (applicationURL == nil) {
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFileNoSuchFileError
                                     userInfo:@{ NSLocalizedDescriptionKey : @"Application URL must not be nil." }];
        }
        return nil;
    }

    NSMutableDictionary *mergedConfig = configuration != nil
        ? [configuration mutableCopy]
        : [NSMutableDictionary dictionary];
    if (urls != nil && [urls count] > 0 && mergedConfig[NSWorkspaceLaunchConfigurationArguments] == nil) {
        NSBundle *appBundle = [NSBundle bundleWithURL:applicationURL];
        NSString *bundleID = [appBundle bundleIdentifier];
        if (bundleID != nil) {
            BOOL opened = [self openURLs:urls
                 withAppBundleIdentifier:bundleID
                                 options:options
          additionalEventParamDescriptor:nil
                       launchIdentifiers:NULL];
            if (opened) {
                return [[NSRunningApplication runningApplicationsWithBundleIdentifier:bundleID] firstObject];
            }
        }
    }

    return [self launchApplicationAtURL:applicationURL
                                options:options
                          configuration:mergedConfig
                                  error:error];
}

- (BOOL)accessibilityDisplayShouldIncreaseContrast
{
    return NO;
}

- (BOOL)accessibilityDisplayShouldDifferentiateWithoutColor
{
    return NO;
}

- (BOOL)accessibilityDisplayShouldReduceTransparency
{
    return NO;
}

@end

@implementation NSTabViewItem (ATOSXFillins)

+ (instancetype)tabViewItemWithViewController:(NSViewController *)viewController
{
    NSTabViewItem *item = [[self alloc] initWithIdentifier:viewController];
    [item setViewController:viewController];
    if (viewController != nil) {
        [item setView:[viewController view]];
        if ([viewController title] != nil) {
            [item setLabel:[viewController title]];
        }
    }
    return item;
}

- (NSImage *)image
{
    return objc_getAssociatedObject(self, &ATNSTabViewItemImageKey);
}

- (void)setImage:(NSImage *)image
{
    objc_setAssociatedObject(self, &ATNSTabViewItemImageKey, image, OBJC_ASSOCIATION_RETAIN);
}

- (NSViewController *)viewController
{
    return objc_getAssociatedObject(self, &ATNSTabViewItemViewControllerKey);
}

- (void)setViewController:(NSViewController *)viewController
{
    objc_setAssociatedObject(self,
                             &ATNSTabViewItemViewControllerKey,
                             viewController,
                             OBJC_ASSOCIATION_RETAIN);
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

@implementation NSTableColumn (ATOSXFillins)

- (NSString *)title
{
    return [[self headerCell] stringValue];
}

- (void)setTitle:(NSString *)title
{
    [[self headerCell] setStringValue:(title ?: @"")];
}

@end
