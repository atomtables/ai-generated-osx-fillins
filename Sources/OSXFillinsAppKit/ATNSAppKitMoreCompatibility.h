#import <AppKit/AppKit.h>

APPKIT_EXTERN NSString * const NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification;

@interface NSWorkspace (ATOSXFillins)
- (NSRunningApplication *)openURL:(NSURL *)url
                          options:(NSWorkspaceLaunchOptions)options
                    configuration:(NSDictionary *)configuration
                            error:(NSError **)error;
- (NSRunningApplication *)openURLs:(NSArray *)urls
              withApplicationAtURL:(NSURL *)applicationURL
                           options:(NSWorkspaceLaunchOptions)options
                     configuration:(NSDictionary *)configuration
                             error:(NSError **)error;
@property (readonly) BOOL accessibilityDisplayShouldIncreaseContrast;
@property (readonly) BOOL accessibilityDisplayShouldDifferentiateWithoutColor;
@property (readonly) BOOL accessibilityDisplayShouldReduceTransparency;
@end

@interface NSTabViewItem (ATOSXFillins)
+ (instancetype)tabViewItemWithViewController:(NSViewController *)viewController;
@property (strong) NSImage *image;
@property (strong) NSViewController *viewController;
@end

@interface NSOutlineView (ATOSXFillins)
- (NSInteger)numberOfChildrenOfItem:(id)item;
- (id)child:(NSInteger)index ofItem:(id)item;
@end

@interface NSTableColumn (ATOSXFillins)
@property (copy) NSString *title;
@end
