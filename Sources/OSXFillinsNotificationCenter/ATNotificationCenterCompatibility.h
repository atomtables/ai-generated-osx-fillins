#import <AppKit/AppKit.h>

typedef NS_ENUM(NSUInteger, NCUpdateResult) {
    NCUpdateResultNewData = 0,
    NCUpdateResultNoData  = 1,
    NCUpdateResultFailed  = 2,
};

@protocol NCWidgetProviding <NSObject>
@optional
- (void)widgetPerformUpdateWithCompletionHandler:(void (^)(NCUpdateResult result))completionHandler;
- (NSEdgeInsets)widgetMarginInsetsForProposedMarginInsets:(NSEdgeInsets)defaultMarginInset;
@property (readonly) BOOL widgetAllowsEditing;
- (void)widgetDidBeginEditing;
- (void)widgetDidEndEditing;
@end

@interface NCWidgetController : NSObject
+ (instancetype)widgetController;
+ (instancetype)defaultWidgetController;
- (void)setHasContent:(BOOL)flag forWidgetWithBundleIdentifier:(NSString *)bundleID;
@end

@interface NCWidgetListViewController : NSViewController
@property (copy) NSArray *contents;
@property (weak) id delegate;
@property NSUInteger minimumVisibleRowCount;
@property BOOL hasDividerLines;
@property BOOL editing;
@property BOOL showsAddButtonWhenEditing;
- (NSViewController *)viewControllerAtRow:(NSUInteger)row makeIfNecessary:(BOOL)makeIfNecesary;
- (NSUInteger)rowForViewController:(NSViewController *)viewController;
@end

@interface NCWidgetSearchViewController : NSViewController
@property (weak) id delegate;
@property (copy) NSArray *searchResults;
@property (copy) NSString *searchDescription;
@property (copy) NSString *searchResultsPlaceholderString;
@property (copy) NSString *searchResultKeyPath;
@end
