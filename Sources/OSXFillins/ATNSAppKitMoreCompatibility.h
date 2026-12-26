#import <AppKit/AppKit.h>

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
@end

@interface NSWindow (ATOSXFillinsTitlebar)
- (void)addTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)controller;
- (void)insertTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)controller atIndex:(NSInteger)index;
- (void)removeTitlebarAccessoryViewControllerAtIndex:(NSInteger)index;
@end

@interface NSTabViewItem (ATOSXFillins)
+ (instancetype)tabViewItemWithViewController:(NSViewController *)viewController;
@end

@interface NSOutlineView (ATOSXFillins)
- (NSInteger)numberOfChildrenOfItem:(id)item;
- (id)child:(NSInteger)index ofItem:(id)item;
@end

@interface NSNib (ATOSXFillins)
- (void)prepareForInterfaceBuilder;
@end
