#import "ATNSAppKitCompatibility.h"

#import <objc/runtime.h>

static char ATNSConstraintActiveAssociationKey;
static char ATNSViewGestureRecognizersAssociationKey;

@implementation NSLayoutConstraint (ATOSXFillins)

- (BOOL)isActive
{
    NSNumber *active = objc_getAssociatedObject(self, &ATNSConstraintActiveAssociationKey);
    return active == nil ? NO : [active boolValue];
}

- (void)setActive:(BOOL)active
{
    NSNumber *previous = objc_getAssociatedObject(self, &ATNSConstraintActiveAssociationKey);
    BOOL wasActive = previous == nil ? NO : [previous boolValue];
    if (wasActive == active) return;

    id firstItem = [self firstItem];
    id secondItem = [self secondItem];
    if (active) {
        if ([firstItem respondsToSelector:@selector(addConstraint:)]) {
            [firstItem addConstraint:self];
        } else if ([secondItem respondsToSelector:@selector(addConstraint:)]) {
            [secondItem addConstraint:self];
        }
    } else {
        if ([firstItem respondsToSelector:@selector(removeConstraint:)]) {
            [firstItem removeConstraint:self];
        } else if ([secondItem respondsToSelector:@selector(removeConstraint:)]) {
            [secondItem removeConstraint:self];
        }
    }
    objc_setAssociatedObject(self, &ATNSConstraintActiveAssociationKey,
                             @(active), OBJC_ASSOCIATION_RETAIN);
}

+ (void)activateConstraints:(NSArray *)constraints
{
    for (NSLayoutConstraint *constraint in constraints) {
        constraint.active = YES;
    }
}

+ (void)deactivateConstraints:(NSArray *)constraints
{
    for (NSLayoutConstraint *constraint in constraints) {
        constraint.active = NO;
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

@implementation NSClipView (ATOSXFillins)
- (NSPoint)constrainScrollPoint:(NSPoint)newOrigin
{
    NSRect visible = [self bounds];
    NSRect document = [[self documentView] bounds];
    CGFloat minX = 0.0;
    CGFloat minY = 0.0;
    CGFloat maxX = MAX(0.0, NSMaxX(document) - NSWidth(visible));
    CGFloat maxY = MAX(0.0, NSMaxY(document) - NSHeight(visible));
    return NSMakePoint(MIN(MAX(newOrigin.x, minX), maxX),
                       MIN(MAX(newOrigin.y, minY), maxY));
}
@end

@implementation NSView (ATOSXFillinsGestures)
- (NSMutableArray *)ATGestureRecognizers
{
    NSMutableArray *recognizers = objc_getAssociatedObject(self, &ATNSViewGestureRecognizersAssociationKey);
    if (recognizers == nil) {
        recognizers = [NSMutableArray array];
        objc_setAssociatedObject(self, &ATNSViewGestureRecognizersAssociationKey,
                                 recognizers, OBJC_ASSOCIATION_RETAIN);
    }
    return recognizers;
}
- (void)addGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer
{
    NSMutableArray *recognizers = [self ATGestureRecognizers];
    if (![recognizers containsObject:gestureRecognizer]) {
        [recognizers addObject:gestureRecognizer];
    }
}
- (void)removeGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer
{
    [[self ATGestureRecognizers] removeObject:gestureRecognizer];
}
@end
