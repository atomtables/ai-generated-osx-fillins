#import "ATNSAppKitCompatibility.h"

#import <objc/runtime.h>

NSString * const NSAppearanceNameVibrantDark  = @"NSAppearanceNameVibrantDark";
NSString * const NSAppearanceNameVibrantLight = @"NSAppearanceNameVibrantLight";

const CGFloat NSFontWeightUltraLight = -0.8;
const CGFloat NSFontWeightThin       = -0.6;
const CGFloat NSFontWeightLight      = -0.4;
const CGFloat NSFontWeightRegular    =  0.0;
const CGFloat NSFontWeightMedium     =  0.23;
const CGFloat NSFontWeightSemibold   =  0.3;
const CGFloat NSFontWeightBold       =  0.4;
const CGFloat NSFontWeightHeavy      =  0.56;
const CGFloat NSFontWeightBlack      =  0.62;

const CGFloat NSFontWidthCondensed = -0.2;
const CGFloat NSFontWidthStandard  =  0.0;
const CGFloat NSFontWidthExpanded  =  0.2;

NSString * const NSImageNameGoLeftSmall          = @"NSGoLeftSmallTemplate";
NSString * const NSImageNameGoRightSmall         = @"NSGoRightSmallTemplate";
NSString * const NSPopoverCloseReasonUserInfoKey = @"NSPopoverCloseReasonKey";
NSString * const NSUserActivityDocumentURLKey    = @"NSUserActivityDocumentURLKey";

static NSView *ATFindLowestCommonAncestorView(id firstItem, id secondItem)
{
    if (secondItem == nil) {
        return [firstItem isKindOfClass:[NSView class]] ? (NSView *)firstItem : nil;
    }
    if (![firstItem isKindOfClass:[NSView class]] || ![secondItem isKindOfClass:[NSView class]]) {
        return nil;
    }

    NSMutableSet *ancestors = [NSMutableSet set];
    NSView *cursor = (NSView *)firstItem;
    while (cursor != nil) {
        [ancestors addObject:cursor];
        cursor = [cursor superview];
    }

    cursor = (NSView *)secondItem;
    while (cursor != nil) {
        if ([ancestors containsObject:cursor]) {
            return cursor;
        }
        cursor = [cursor superview];
    }
    return nil;
}

static char ATNSConstraintHostKey;
static char ATNSClipViewInsetsKey;
static char ATNSClipViewAutoInsetsKey;
static char ATNSScrollViewAutoInsetsKey;
static char ATNSScrollViewInsetsKey;
static char ATNSScrollViewScrollerInsetsKey;

@implementation NSLayoutConstraint (ATOSXFillins)

- (BOOL)isActive
{
    NSView *host = objc_getAssociatedObject(self, &ATNSConstraintHostKey);
    if (host != nil) {
        return [[host constraints] containsObject:self];
    }
    NSView *lca = ATFindLowestCommonAncestorView([self firstItem], [self secondItem]);
    return lca != nil && [[lca constraints] containsObject:self];
}

- (void)setActive:(BOOL)active
{
    BOOL currentlyActive = [self isActive];
    if (currentlyActive == active) {
        return;
    }

    if (active) {
        NSView *lca = ATFindLowestCommonAncestorView([self firstItem], [self secondItem]);
        if (lca == nil) {
            [NSException raise:NSInvalidArgumentException
                        format:@"Unable to activate constraint %@ because items have no common ancestor view.", self];
        }
        [lca addConstraint:self];
        objc_setAssociatedObject(self, &ATNSConstraintHostKey, lca, OBJC_ASSOCIATION_ASSIGN);
    } else {
        NSView *host = objc_getAssociatedObject(self, &ATNSConstraintHostKey);
        if (host == nil) {
            host = ATFindLowestCommonAncestorView([self firstItem], [self secondItem]);
        }
        if (host != nil) {
            [host removeConstraint:self];
        }
        objc_setAssociatedObject(self, &ATNSConstraintHostKey, nil, OBJC_ASSOCIATION_ASSIGN);
    }
}

+ (void)activateConstraints:(NSArray *)constraints
{
    if (constraints == nil) {
        return;
    }
    for (NSLayoutConstraint *constraint in constraints) {
        [constraint setActive:YES];
    }
}

+ (void)deactivateConstraints:(NSArray *)constraints
{
    if (constraints == nil) {
        return;
    }
    for (NSLayoutConstraint *constraint in constraints) {
        [constraint setActive:NO];
    }
}

@end

@implementation NSColor (ATOSXFillins)

+ (NSColor *)labelColor
{
    return [NSColor controlTextColor];
}

+ (NSColor *)secondaryLabelColor
{
    return [NSColor disabledControlTextColor];
}

+ (NSColor *)tertiaryLabelColor
{
    return [[NSColor disabledControlTextColor] colorWithAlphaComponent:0.75];
}

+ (NSColor *)quaternaryLabelColor
{
    return [[NSColor disabledControlTextColor] colorWithAlphaComponent:0.5];
}

@end

@implementation NSFont (ATOSXFillins)

+ (NSFont *)systemFontOfSize:(CGFloat)fontSize weight:(CGFloat)weight
{
    CGFloat size = (fontSize > 0.0) ? fontSize : [NSFont systemFontSize];
    if (weight >= NSFontWeightSemibold - 0.01) {
        return [NSFont boldSystemFontOfSize:size];
    }
    NSFont *base = [NSFont systemFontOfSize:size];
    if (base == nil) {
        return nil;
    }
    if (weight < -0.2) {
        NSFont *lighter = [[NSFontManager sharedFontManager] convertWeight:NO ofFont:base];
        if (lighter != nil) {
            return lighter;
        }
    } else if (weight > 0.15) {
        NSFont *heavier = [[NSFontManager sharedFontManager] convertWeight:YES ofFont:base];
        if (heavier != nil) {
            return heavier;
        }
    }
    return base;
}

+ (NSFont *)monospacedDigitSystemFontOfSize:(CGFloat)fontSize weight:(CGFloat)weight
{
    return [self systemFontOfSize:fontSize weight:weight];
}

+ (NSFont *)monospacedSystemFontOfSize:(CGFloat)fontSize weight:(CGFloat)weight
{
    CGFloat size = (fontSize > 0.0) ? fontSize : [NSFont systemFontSize];
    NSFont *fixed = [NSFont userFixedPitchFontOfSize:size];
    if (fixed == nil) {
        return [self systemFontOfSize:size weight:weight];
    }
    if (weight >= NSFontWeightSemibold - 0.01) {
        NSFont *boldFixed = [[NSFontManager sharedFontManager] convertFont:fixed toHaveTrait:NSBoldFontMask];
        if (boldFixed != nil) {
            return boldFixed;
        }
    }
    return fixed;
}

@end

@implementation NSAppearance (ATOSXFillins)

- (BOOL)allowsVibrancy
{
    NSString *name = nil;
    SEL nameSel = NSSelectorFromString(@"name");
    if ([self respondsToSelector:nameSel]) {
        @try {
            name = [self valueForKey:@"name"];
        } @catch (NSException *exception) {
            (void)exception;
            name = nil;
        }
    }
    return [name isEqualToString:NSAppearanceNameVibrantDark] ||
           [name isEqualToString:NSAppearanceNameVibrantLight];
}

@end

@implementation NSClipView (ATOSXFillins)

- (NSEdgeInsets)contentInsets
{
    NSValue *value = objc_getAssociatedObject(self, &ATNSClipViewInsetsKey);
    return value != nil ? [value edgeInsetsValue] : NSEdgeInsetsZero;
}

- (void)setContentInsets:(NSEdgeInsets)contentInsets
{
    objc_setAssociatedObject(self,
                             &ATNSClipViewInsetsKey,
                             [NSValue valueWithEdgeInsets:contentInsets],
                             OBJC_ASSOCIATION_RETAIN);
}

- (BOOL)automaticallyAdjustsContentInsets
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSClipViewAutoInsetsKey);
    return value != nil ? [value boolValue] : YES;
}

- (void)setAutomaticallyAdjustsContentInsets:(BOOL)automaticallyAdjustsContentInsets
{
    objc_setAssociatedObject(self,
                             &ATNSClipViewAutoInsetsKey,
                             @(automaticallyAdjustsContentInsets),
                             OBJC_ASSOCIATION_RETAIN);
}

@end

@implementation NSScrollView (ATOSXFillins)

- (BOOL)automaticallyAdjustsContentInsets
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSScrollViewAutoInsetsKey);
    return value != nil ? [value boolValue] : YES;
}

- (void)setAutomaticallyAdjustsContentInsets:(BOOL)automaticallyAdjustsContentInsets
{
    objc_setAssociatedObject(self,
                             &ATNSScrollViewAutoInsetsKey,
                             @(automaticallyAdjustsContentInsets),
                             OBJC_ASSOCIATION_RETAIN);
}

- (NSEdgeInsets)contentInsets
{
    NSValue *value = objc_getAssociatedObject(self, &ATNSScrollViewInsetsKey);
    return value != nil ? [value edgeInsetsValue] : NSEdgeInsetsZero;
}

- (void)setContentInsets:(NSEdgeInsets)contentInsets
{
    objc_setAssociatedObject(self,
                             &ATNSScrollViewInsetsKey,
                             [NSValue valueWithEdgeInsets:contentInsets],
                             OBJC_ASSOCIATION_RETAIN);
    [[self contentView] setContentInsets:contentInsets];
}

- (NSEdgeInsets)scrollerInsets
{
    NSValue *value = objc_getAssociatedObject(self, &ATNSScrollViewScrollerInsetsKey);
    return value != nil ? [value edgeInsetsValue] : NSEdgeInsetsZero;
}

- (void)setScrollerInsets:(NSEdgeInsets)scrollerInsets
{
    objc_setAssociatedObject(self,
                             &ATNSScrollViewScrollerInsetsKey,
                             [NSValue valueWithEdgeInsets:scrollerInsets],
                             OBJC_ASSOCIATION_RETAIN);
}

@end
