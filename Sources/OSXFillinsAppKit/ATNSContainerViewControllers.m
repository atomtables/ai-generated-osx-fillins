#import "ATNSContainerViewControllers.h"

#import <objc/runtime.h>

/* NSSplitViewItem */

@implementation NSSplitViewItem

+ (instancetype)splitViewItemWithViewController:(NSViewController *)viewController
{
    NSSplitViewItem *item = [[self alloc] init];
    item->_viewController = viewController;
    item->_collapsed = NO;
    item->_canCollapse = NO;
    item->_holdingPriority = NSLayoutPriorityDefaultLow;
    return item;
}

- (NSDictionary *)animations { return @{}; }
- (void)setAnimations:(NSDictionary *)dict { (void)dict; }
- (id)animationForKey:(NSString *)key { (void)key; return nil; }
- (instancetype)animator { return self; }
+ (id)defaultAnimationForKey:(NSString *)key { (void)key; return nil; }

@end

/* NSSplitViewController */

@interface NSSplitViewController ()
@property (nonatomic, strong) NSMutableArray *mutableSplitViewItems;
@end

@implementation NSSplitViewController

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self != nil) {
        _mutableSplitViewItems = [NSMutableArray array];
    }
    return self;
}

- (void)loadView
{
    if (_splitView == nil) {
        _splitView = [[NSSplitView alloc] initWithFrame:NSMakeRect(0.0, 0.0, 640.0, 480.0)];
        [_splitView setVertical:YES];
        [_splitView setDividerStyle:NSSplitViewDividerStyleThin];
        [_splitView setDelegate:self];
    }
    [self setView:_splitView];
    [self viewDidLoad];
}

- (NSSplitView *)splitView
{
    if (_splitView == nil) {
        (void)[self view];
    }
    return _splitView;
}

- (NSArray *)splitViewItems
{
    return [_mutableSplitViewItems copy];
}

- (void)setSplitViewItems:(NSArray *)splitViewItems
{
    for (NSSplitViewItem *item in [_mutableSplitViewItems copy]) {
        [self removeSplitViewItem:item];
    }
    for (NSSplitViewItem *item in splitViewItems) {
        [self addSplitViewItem:item];
    }
}

- (void)addSplitViewItem:(NSSplitViewItem *)splitViewItem
{
    [self insertSplitViewItem:splitViewItem atIndex:(NSInteger)[_mutableSplitViewItems count]];
}

- (void)insertSplitViewItem:(NSSplitViewItem *)splitViewItem atIndex:(NSInteger)index
{
    if (splitViewItem == nil || [splitViewItem viewController] == nil) {
        return;
    }
    NSInteger clamped = index;
    if (clamped < 0) clamped = 0;
    if (clamped > (NSInteger)[_mutableSplitViewItems count]) clamped = (NSInteger)[_mutableSplitViewItems count];

    [_mutableSplitViewItems insertObject:splitViewItem atIndex:(NSUInteger)clamped];
    [self insertChildViewController:[splitViewItem viewController] atIndex:clamped];

    if ([self isViewLoaded] || _splitView != nil) {
        NSView *childView = [[splitViewItem viewController] view];
        [_splitView addSubview:childView];
        [_splitView adjustSubviews];
    }
}

- (void)removeSplitViewItem:(NSSplitViewItem *)splitViewItem
{
    if (splitViewItem == nil) {
        return;
    }
    NSUInteger index = [_mutableSplitViewItems indexOfObjectIdenticalTo:splitViewItem];
    if (index == NSNotFound) {
        return;
    }
    [[[splitViewItem viewController] view] removeFromSuperview];
    [[splitViewItem viewController] removeFromParentViewController];
    [_mutableSplitViewItems removeObjectAtIndex:index];
    if (_splitView != nil) {
        [_splitView adjustSubviews];
    }
}

- (NSSplitViewItem *)splitViewItemForViewController:(NSViewController *)viewController
{
    for (NSSplitViewItem *item in _mutableSplitViewItems) {
        if ([item viewController] == viewController) {
            return item;
        }
    }
    return nil;
}

- (IBAction)toggleSidebar:(id)sender
{
    (void)sender;
    if ([_mutableSplitViewItems count] > 0) {
        NSSplitViewItem *first = _mutableSplitViewItems[0];
        first.collapsed = !first.isCollapsed;
        [[[first viewController] view] setHidden:first.isCollapsed];
        [_splitView adjustSubviews];
    }
}

- (BOOL)splitView:(NSSplitView *)splitView canCollapseSubview:(NSView *)subview
{
    (void)splitView;
    for (NSSplitViewItem *item in _mutableSplitViewItems) {
        if ([[item viewController] view] == subview) {
            return item.canCollapse;
        }
    }
    return NO;
}

@end

/* NSTabViewController */

@interface NSTabViewController ()
@property (nonatomic, strong) NSMutableArray *mutableTabViewItems;
@end

@implementation NSTabViewController

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self != nil) {
        _mutableTabViewItems = [NSMutableArray array];
        _tabStyle = NSTabViewControllerTabStyleSegmentedControlOnTop;
        _selectedTabViewItemIndex = -1;
        _canPropagateSelectedChildViewControllerTitle = YES;
    }
    return self;
}

- (void)loadView
{
    if (_tabView == nil) {
        _tabView = [[NSTabView alloc] initWithFrame:NSMakeRect(0.0, 0.0, 480.0, 320.0)];
        [_tabView setDelegate:self];
    }
    [self setView:_tabView];
    [self viewDidLoad];
}

- (NSTabView *)tabView
{
    if (_tabView == nil) {
        (void)[self view];
    }
    return _tabView;
}

- (NSArray *)tabViewItems
{
    return [_mutableTabViewItems copy];
}

- (void)setTabViewItems:(NSArray *)tabViewItems
{
    for (NSTabViewItem *item in [_mutableTabViewItems copy]) {
        [self removeTabViewItem:item];
    }
    for (NSTabViewItem *item in tabViewItems) {
        [self addTabViewItem:item];
    }
}

- (void)addTabViewItem:(NSTabViewItem *)tabViewItem
{
    [self insertTabViewItem:tabViewItem atIndex:(NSInteger)[_mutableTabViewItems count]];
}

- (void)insertTabViewItem:(NSTabViewItem *)tabViewItem atIndex:(NSInteger)index
{
    if (tabViewItem == nil) {
        return;
    }
    NSInteger clamped = index;
    if (clamped < 0) clamped = 0;
    if (clamped > (NSInteger)[_mutableTabViewItems count]) clamped = (NSInteger)[_mutableTabViewItems count];

    [_mutableTabViewItems insertObject:tabViewItem atIndex:(NSUInteger)clamped];
    [[self tabView] insertTabViewItem:tabViewItem atIndex:clamped];
    if (_selectedTabViewItemIndex < 0 && [_mutableTabViewItems count] > 0) {
        _selectedTabViewItemIndex = 0;
        [[self tabView] selectTabViewItemAtIndex:0];
    }
}

- (void)removeTabViewItem:(NSTabViewItem *)tabViewItem
{
    if (tabViewItem == nil) {
        return;
    }
    NSUInteger index = [_mutableTabViewItems indexOfObjectIdenticalTo:tabViewItem];
    if (index == NSNotFound) {
        return;
    }
    [_mutableTabViewItems removeObjectAtIndex:index];
    [[self tabView] removeTabViewItem:tabViewItem];
}

- (NSTabViewItem *)tabViewItemForViewController:(NSViewController *)viewController
{
    for (NSTabViewItem *item in _mutableTabViewItems) {
        if ([item view] == [viewController view]) {
            return item;
        }
    }
    return nil;
}

- (void)setSelectedTabViewItemIndex:(NSInteger)selectedTabViewItemIndex
{
    _selectedTabViewItemIndex = selectedTabViewItemIndex;
    if (selectedTabViewItemIndex >= 0 &&
        selectedTabViewItemIndex < (NSInteger)[_mutableTabViewItems count]) {
        [[self tabView] selectTabViewItemAtIndex:selectedTabViewItemIndex];
    }
}

@end

/* NSTitlebarAccessoryViewController */

@implementation NSTitlebarAccessoryViewController

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self != nil) {
        _layoutAttribute = NSLayoutAttributeBottom;
        _fullScreenMinHeight = 0.0;
    }
    return self;
}

@end

/* NSWindow titlebar accessory storage */

static char ATNSTitlebarControllersKey;

@implementation NSWindow (ATOSXFillinsTitlebar)

- (NSMutableArray *)ATMutableTitlebarControllers
{
    NSMutableArray *controllers = objc_getAssociatedObject(self, &ATNSTitlebarControllersKey);
    if (controllers == nil) {
        controllers = [NSMutableArray array];
        objc_setAssociatedObject(self, &ATNSTitlebarControllersKey, controllers, OBJC_ASSOCIATION_RETAIN);
    }
    return controllers;
}

- (NSArray *)titlebarAccessoryViewControllers
{
    NSArray *controllers = objc_getAssociatedObject(self, &ATNSTitlebarControllersKey);
    return controllers != nil ? [controllers copy] : @[];
}

- (void)setTitlebarAccessoryViewControllers:(NSArray *)titlebarAccessoryViewControllers
{
    NSMutableArray *existing = [self ATMutableTitlebarControllers];
    while ([existing count] > 0) {
        [self removeTitlebarAccessoryViewControllerAtIndex:0];
    }
    for (NSTitlebarAccessoryViewController *vc in titlebarAccessoryViewControllers) {
        [self addTitlebarAccessoryViewController:vc];
    }
}

- (void)addTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)childViewController
{
    [self insertTitlebarAccessoryViewController:childViewController
                                        atIndex:(NSInteger)[[self ATMutableTitlebarControllers] count]];
}

- (void)insertTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)childViewController
                                      atIndex:(NSInteger)index
{
    if (childViewController == nil) {
        return;
    }
    NSMutableArray *controllers = [self ATMutableTitlebarControllers];
    NSInteger clamped = index;
    if (clamped < 0) clamped = 0;
    if (clamped > (NSInteger)[controllers count]) clamped = (NSInteger)[controllers count];
    [controllers insertObject:childViewController atIndex:(NSUInteger)clamped];

    /* Best-effort attachment at top of contentView since 10.9 NSThemeFrame lacks titlebar accessories. */
    NSView *content = [self contentView];
    NSView *accessoryView = [childViewController view];
    if (content != nil && accessoryView != nil) {
        [childViewController viewWillAppear];
        NSRect bounds = [content bounds];
        CGFloat height = NSHeight([accessoryView frame]);
        if (height <= 0.0) height = 28.0;
        [accessoryView setFrame:NSMakeRect(0.0, NSMaxY(bounds) - height, NSWidth(bounds), height)];
        [accessoryView setAutoresizingMask:(NSViewWidthSizable | NSViewMinYMargin)];
        [content addSubview:accessoryView positioned:NSWindowAbove relativeTo:nil];
        [childViewController viewDidAppear];
    }
}

- (void)removeTitlebarAccessoryViewControllerAtIndex:(NSInteger)index
{
    NSMutableArray *controllers = objc_getAssociatedObject(self, &ATNSTitlebarControllersKey);
    if (controllers == nil || index < 0 || index >= (NSInteger)[controllers count]) {
        return;
    }
    NSTitlebarAccessoryViewController *vc = controllers[(NSUInteger)index];
    [vc viewWillDisappear];
    [[vc view] removeFromSuperview];
    [vc viewDidDisappear];
    [controllers removeObjectAtIndex:(NSUInteger)index];
}

@end
