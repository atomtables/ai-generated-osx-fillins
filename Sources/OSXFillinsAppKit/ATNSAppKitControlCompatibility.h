#import <AppKit/AppKit.h>

#import "ATCompatibilityMacros.h"
#import "ATNSGeometryCompatibility.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSImageResizingMode) {
    NSImageResizingModeStretch = 0,
    NSImageResizingModeTile    = 1,
};
#endif

@interface NSControl (ATOSXFillins)
@property (getter=isHighlighted) BOOL highlighted;
@property NSControlSize controlSize;
@property NSLineBreakMode lineBreakMode;
@property BOOL usesSingleLineMode;
- (NSSize)sizeThatFits:(NSSize)size;
- (NSRect)expansionFrameWithFrame:(NSRect)contentFrame;
- (void)drawWithExpansionFrame:(NSRect)contentFrame inView:(NSView *)view;
- (void)editWithFrame:(NSRect)rect
               editor:(NSText *)textObj
             delegate:(id)delegate
                event:(NSEvent *)event;
- (void)selectWithFrame:(NSRect)rect
                 editor:(NSText *)textObj
               delegate:(id)delegate
                  start:(NSInteger)selStart
                 length:(NSInteger)selLength;
- (void)endEditing:(NSText *)textObj;
@end

@interface NSTextField (ATOSXFillins)
@property (copy) NSString *placeholderString;
@property (copy) NSAttributedString *placeholderAttributedString;
@end

@interface NSSegmentedControl (ATOSXFillins)
- (double)doubleValueForSelectedSegment;
@end

@interface NSGraphicsContext (ATOSXFillins)
+ (NSGraphicsContext *)graphicsContextWithCGContext:(CGContextRef)graphicsPort
                                            flipped:(BOOL)initialFlippedState;
@property (readonly) CGContextRef CGContext;
@end

@interface NSImage (ATOSXFillins)
@property NSEdgeInsets capInsets;
@property NSImageResizingMode resizingMode;
@end
