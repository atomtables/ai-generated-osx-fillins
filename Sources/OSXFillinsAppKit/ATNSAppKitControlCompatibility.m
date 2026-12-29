#import "ATNSAppKitControlCompatibility.h"

#import <objc/runtime.h>

static char ATNSImageCapInsetsKey;
static char ATNSImageResizingModeKey;

@implementation NSControl (ATOSXFillins)

- (BOOL)isHighlighted
{
    return [[self cell] isHighlighted];
}

- (void)setHighlighted:(BOOL)highlighted
{
    [[self cell] setHighlighted:highlighted];
}

- (NSControlSize)controlSize
{
    return [[self cell] controlSize];
}

- (void)setControlSize:(NSControlSize)controlSize
{
    [[self cell] setControlSize:controlSize];
}

- (NSLineBreakMode)lineBreakMode
{
    return [[self cell] lineBreakMode];
}

- (void)setLineBreakMode:(NSLineBreakMode)lineBreakMode
{
    [[self cell] setLineBreakMode:lineBreakMode];
}

- (BOOL)usesSingleLineMode
{
    return [[self cell] usesSingleLineMode];
}

- (void)setUsesSingleLineMode:(BOOL)usesSingleLineMode
{
    [[self cell] setUsesSingleLineMode:usesSingleLineMode];
}

- (NSSize)sizeThatFits:(NSSize)size
{
    NSCell *cell = [self cell];
    if (cell == nil) {
        return [self intrinsicContentSize];
    }
    NSRect bounds = NSMakeRect(0.0,
                               0.0,
                               size.width > 0.0 ? size.width : CGFLOAT_MAX,
                               size.height > 0.0 ? size.height : CGFLOAT_MAX);
    return [cell cellSizeForBounds:bounds];
}

- (NSRect)expansionFrameWithFrame:(NSRect)contentFrame
{
    NSCell *cell = [self cell];
    if (cell != nil && [cell respondsToSelector:@selector(expansionFrameWithFrame:inView:)]) {
        return [cell expansionFrameWithFrame:contentFrame inView:self];
    }
    return NSZeroRect;
}

- (void)drawWithExpansionFrame:(NSRect)contentFrame inView:(NSView *)view
{
    NSCell *cell = [self cell];
    if (cell != nil && [cell respondsToSelector:@selector(drawWithExpansionFrame:inView:)]) {
        [cell drawWithExpansionFrame:contentFrame inView:view];
    }
}

- (void)editWithFrame:(NSRect)rect
               editor:(NSText *)textObj
             delegate:(id)delegate
                event:(NSEvent *)event
{
    NSCell *cell = [self cell];
    if (cell != nil) {
        [cell editWithFrame:rect inView:self editor:textObj delegate:delegate event:event];
    }
}

- (void)selectWithFrame:(NSRect)rect
                 editor:(NSText *)textObj
               delegate:(id)delegate
                  start:(NSInteger)selStart
                 length:(NSInteger)selLength
{
    NSCell *cell = [self cell];
    if (cell != nil) {
        [cell selectWithFrame:rect inView:self editor:textObj delegate:delegate start:selStart length:selLength];
    }
}

- (void)endEditing:(NSText *)textObj
{
    NSCell *cell = [self cell];
    if (cell != nil) {
        [cell endEditing:textObj];
    }
}

@end

@implementation NSTextField (ATOSXFillins)

- (NSString *)placeholderString
{
    return [(NSTextFieldCell *)[self cell] placeholderString];
}

- (void)setPlaceholderString:(NSString *)placeholderString
{
    [(NSTextFieldCell *)[self cell] setPlaceholderString:placeholderString];
}

- (NSAttributedString *)placeholderAttributedString
{
    return [(NSTextFieldCell *)[self cell] placeholderAttributedString];
}

- (void)setPlaceholderAttributedString:(NSAttributedString *)placeholderAttributedString
{
    [(NSTextFieldCell *)[self cell] setPlaceholderAttributedString:placeholderAttributedString];
}

@end

@implementation NSSegmentedControl (ATOSXFillins)

- (double)doubleValueForSelectedSegment
{
    NSInteger selected = [self selectedSegment];
    if (selected < 0) {
        return 0.0;
    }
    return [self doubleValue];
}

@end

@implementation NSGraphicsContext (ATOSXFillins)

+ (NSGraphicsContext *)graphicsContextWithCGContext:(CGContextRef)graphicsPort
                                            flipped:(BOOL)initialFlippedState
{
    if (graphicsPort == NULL) {
        return nil;
    }
    return [NSGraphicsContext graphicsContextWithGraphicsPort:graphicsPort
                                                      flipped:initialFlippedState];
}

- (CGContextRef)CGContext
{
    return (CGContextRef)[self graphicsPort];
}

@end

@implementation NSImage (ATOSXFillins)

- (NSEdgeInsets)capInsets
{
    NSValue *value = objc_getAssociatedObject(self, &ATNSImageCapInsetsKey);
    return value != nil ? [value edgeInsetsValue] : NSEdgeInsetsZero;
}

- (void)setCapInsets:(NSEdgeInsets)capInsets
{
    objc_setAssociatedObject(self,
                             &ATNSImageCapInsetsKey,
                             [NSValue valueWithEdgeInsets:capInsets],
                             OBJC_ASSOCIATION_RETAIN);
}

- (NSImageResizingMode)resizingMode
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSImageResizingModeKey);
    return value != nil ? (NSImageResizingMode)[value integerValue] : NSImageResizingModeStretch;
}

- (void)setResizingMode:(NSImageResizingMode)resizingMode
{
    objc_setAssociatedObject(self,
                             &ATNSImageResizingModeKey,
                             @(resizingMode),
                             OBJC_ASSOCIATION_RETAIN);
}

@end
