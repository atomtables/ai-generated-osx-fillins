#import "ATNSAppKitControlCompatibility.h"

@implementation NSControl (ATOSXFillins)
- (NSRect)expansionFrameWithFrame:(NSRect)contentFrame
{
    NSRect frame = contentFrame;
    frame.size.width += 8.0;
    frame.size.height += 4.0;
    frame.origin.x -= 4.0;
    frame.origin.y -= 2.0;
    return frame;
}
- (NSSize)sizeThatFits:(NSSize)size
{
    NSRect frame = [self frame];
    if (size.width > 0.0) frame.size.width = size.width;
    if (size.height > 0.0) frame.size.height = size.height;
    [self setFrame:frame];
    return frame.size;
}
- (void)drawWithExpansionFrame:(NSRect)contentFrame inView:(NSView *)view
{
    [self setFrame:contentFrame];
    [self drawRect:contentFrame];
}
- (void)editWithFrame:(NSRect)frame editor:(NSText *)editor delegate:(id)delegate event:(NSEvent *)event
{
    [self setFrame:frame];
    [self.window makeFirstResponder:editor];
    if ([editor isKindOfClass:[NSText class]]) {
        [editor setDelegate:delegate];
    }
}
- (void)endEditing:(NSText *)editor
{
    if ([self.window firstResponder] == editor) {
        [self.window makeFirstResponder:nil];
    }
}
- (void)selectWithFrame:(NSRect)frame editor:(NSText *)editor delegate:(id)delegate start:(NSInteger)start length:(NSInteger)length
{
    [self setFrame:frame];
    [self.window makeFirstResponder:editor];
    if ([editor respondsToSelector:@selector(setSelectedRange:)]) {
        [(NSTextView *)editor setSelectedRange:NSMakeRange(start, length)];
    }
}
@end

@implementation NSSegmentedControl (ATOSXFillins)
- (double)doubleValueForSelectedSegment
{
    NSInteger selected = [self selectedSegment];
    if (selected < 0) return 0.0;
    return [self doubleValue];
}
@end

@implementation NSPopover (ATOSXFillins)
- (BOOL)popoverShouldDetach:(NSPopover *)popover
{
    return NO;
}
@end

@implementation NSGraphicsContext (ATOSXFillins)
+ (NSGraphicsContext *)graphicsContextWithCGContext:(CGContextRef)context flipped:(BOOL)flipped
{
    if (context == NULL) return nil;
    NSGraphicsContext *graphicsContext =
        [NSGraphicsContext graphicsContextWithGraphicsPort:context flipped:flipped];
    return graphicsContext;
}
@end
