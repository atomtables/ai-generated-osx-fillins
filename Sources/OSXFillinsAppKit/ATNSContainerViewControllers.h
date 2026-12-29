#import <AppKit/AppKit.h>

#import "ATCompatibilityMacros.h"
#import "ATNSViewControllerCompatibility.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSSplitViewItemBehavior) {
    NSSplitViewItemBehaviorDefault = 0,
};

typedef NS_ENUM(NSInteger, NSTabViewControllerTabStyle) {
    NSTabViewControllerTabStyleSegmentedControlOnTop    = 0,
    NSTabViewControllerTabStyleSegmentedControlOnBottom = 1,
    NSTabViewControllerTabStyleToolbar                  = 2,
    NSTabViewControllerTabStyleUnspecified              = -1,
};

static const CGFloat NSSplitViewItemUnspecifiedDimension = -1.0;
#endif

@interface NSSplitViewItem : NSObject <NSAnimatablePropertyContainer>
+ (instancetype)splitViewItemWithViewController:(NSViewController *)viewController;
@property (readonly, strong) NSViewController *viewController;
@property (getter=isCollapsed) BOOL collapsed;
@property BOOL canCollapse;
@property NSLayoutPriority holdingPriority;
@end

@interface NSSplitViewController : NSViewController <NSSplitViewDelegate>
@property (nonatomic, strong) NSSplitView *splitView;
@property (copy) NSArray *splitViewItems;
- (void)addSplitViewItem:(NSSplitViewItem *)splitViewItem;
- (void)insertSplitViewItem:(NSSplitViewItem *)splitViewItem atIndex:(NSInteger)index;
- (void)removeSplitViewItem:(NSSplitViewItem *)splitViewItem;
- (NSSplitViewItem *)splitViewItemForViewController:(NSViewController *)viewController;
- (IBAction)toggleSidebar:(id)sender;
@end

@interface NSTabViewController : NSViewController <NSTabViewDelegate>
@property NSTabViewControllerTabStyle tabStyle;
@property (nonatomic, strong) NSTabView *tabView;
@property (copy) NSArray *tabViewItems;
@property (nonatomic) NSInteger selectedTabViewItemIndex;
@property BOOL transitionOptions;
@property BOOL canPropagateSelectedChildViewControllerTitle;
- (void)addTabViewItem:(NSTabViewItem *)tabViewItem;
- (void)insertTabViewItem:(NSTabViewItem *)tabViewItem atIndex:(NSInteger)index;
- (void)removeTabViewItem:(NSTabViewItem *)tabViewItem;
- (NSTabViewItem *)tabViewItemForViewController:(NSViewController *)viewController;
@end

@interface NSTitlebarAccessoryViewController : NSViewController
@property NSLayoutAttribute layoutAttribute;
@property CGFloat fullScreenMinHeight;
@end

@interface NSWindow (ATOSXFillinsTitlebar)
@property (copy) NSArray *titlebarAccessoryViewControllers;
- (void)addTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)childViewController;
- (void)insertTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)childViewController atIndex:(NSInteger)index;
- (void)removeTitlebarAccessoryViewControllerAtIndex:(NSInteger)index;
@end
