#import <AppKit/AppKit.h>

@interface NSControl (ATOSXFillins)
- (NSRect)expansionFrameWithFrame:(NSRect)contentFrame;
- (NSSize)sizeThatFits:(NSSize)size;
- (void)drawWithExpansionFrame:(NSRect)contentFrame inView:(NSView *)view;
- (void)editWithFrame:(NSRect)frame editor:(NSText *)editor delegate:(id)delegate event:(NSEvent *)event;
- (void)endEditing:(NSText *)editor;
- (void)selectWithFrame:(NSRect)frame editor:(NSText *)editor delegate:(id)delegate start:(NSInteger)start length:(NSInteger)length;
@end

@interface NSSegmentedControl (ATOSXFillins)
- (double)doubleValueForSelectedSegment;
@end

@interface NSPopover (ATOSXFillins)
- (BOOL)popoverShouldDetach:(NSPopover *)popover;
@end

@interface NSGraphicsContext (ATOSXFillins)
+ (NSGraphicsContext *)graphicsContextWithCGContext:(CGContextRef)context flipped:(BOOL)flipped;
@end
