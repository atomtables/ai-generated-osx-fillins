#import <AppKit/AppKit.h>

@interface NSLayoutConstraint (ATOSXFillins)
@property (getter=isActive) BOOL active;
+ (void)activateConstraints:(NSArray *)constraints;
+ (void)deactivateConstraints:(NSArray *)constraints;
@end

@interface NSColor (ATOSXFillins)
+ (NSColor *)labelColor;
+ (NSColor *)secondaryLabelColor;
+ (NSColor *)tertiaryLabelColor;
+ (NSColor *)quaternaryLabelColor;
@end

@interface NSClipView (ATOSXFillins)
- (NSPoint)constrainScrollPoint:(NSPoint)newOrigin;
@end

@interface NSView (ATOSXFillinsGestures)
- (void)addGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer;
- (void)removeGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer;
@end
