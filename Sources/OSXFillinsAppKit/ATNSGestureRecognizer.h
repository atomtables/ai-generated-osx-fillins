#import <AppKit/AppKit.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSGestureRecognizerState) {
    NSGestureRecognizerStatePossible  = 0,
    NSGestureRecognizerStateBegan     = 1,
    NSGestureRecognizerStateChanged   = 2,
    NSGestureRecognizerStateEnded     = 3,
    NSGestureRecognizerStateCancelled = 4,
    NSGestureRecognizerStateFailed    = 5,
    NSGestureRecognizerStateRecognized = NSGestureRecognizerStateEnded,
};
#endif

@protocol NSGestureRecognizerDelegate;

@interface NSGestureRecognizer : NSObject <NSCoding>
- (instancetype)initWithTarget:(id)target action:(SEL)action;
@property (weak) id target;
@property SEL action;
@property (readonly) NSGestureRecognizerState state;
@property (weak) id<NSGestureRecognizerDelegate> delegate;
@property (getter=isEnabled) BOOL enabled;
@property (readonly, weak) NSView *view;
@property BOOL delaysPrimaryMouseButtonEvents;
@property BOOL delaysSecondaryMouseButtonEvents;
@property BOOL delaysOtherMouseButtonEvents;
@property BOOL delaysKeyEvents;
@property BOOL delaysMagnificationEvents;
@property BOOL delaysRotationEvents;

- (NSPoint)locationInView:(NSView *)view;
- (void)reset;
- (BOOL)canPreventGestureRecognizer:(NSGestureRecognizer *)preventedGestureRecognizer;
- (BOOL)canBePreventedByGestureRecognizer:(NSGestureRecognizer *)preventingGestureRecognizer;
- (BOOL)shouldRequireFailureOfGestureRecognizer:(NSGestureRecognizer *)otherGestureRecognizer;
- (BOOL)shouldBeRequiredToFailByGestureRecognizer:(NSGestureRecognizer *)otherGestureRecognizer;

- (void)mouseDown:(NSEvent *)event;
- (void)rightMouseDown:(NSEvent *)event;
- (void)otherMouseDown:(NSEvent *)event;
- (void)mouseUp:(NSEvent *)event;
- (void)rightMouseUp:(NSEvent *)event;
- (void)otherMouseUp:(NSEvent *)event;
- (void)mouseDragged:(NSEvent *)event;
- (void)rightMouseDragged:(NSEvent *)event;
- (void)otherMouseDragged:(NSEvent *)event;
- (void)keyDown:(NSEvent *)event;
- (void)keyUp:(NSEvent *)event;
- (void)flagsChanged:(NSEvent *)event;
- (void)magnifyWithEvent:(NSEvent *)event;
- (void)rotateWithEvent:(NSEvent *)event;
@end

@protocol NSGestureRecognizerDelegate <NSObject>
@optional
- (BOOL)gestureRecognizerShouldBegin:(NSGestureRecognizer *)gestureRecognizer;
- (BOOL)gestureRecognizer:(NSGestureRecognizer *)gestureRecognizer
shouldRecognizeSimultaneouslyWithGestureRecognizer:(NSGestureRecognizer *)otherGestureRecognizer;
- (BOOL)gestureRecognizer:(NSGestureRecognizer *)gestureRecognizer
    shouldAttemptToRecognizeWithEvent:(NSEvent *)event;
@end

@interface NSClickGestureRecognizer : NSGestureRecognizer
@property NSUInteger buttonMask;
@property NSInteger numberOfClicksRequired;
@end

@interface NSPanGestureRecognizer : NSGestureRecognizer
@property NSUInteger buttonMask;
- (NSPoint)translationInView:(NSView *)view;
- (void)setTranslation:(NSPoint)translation inView:(NSView *)view;
- (NSPoint)velocityInView:(NSView *)view;
@end

@interface NSPressGestureRecognizer : NSGestureRecognizer
@property NSUInteger buttonMask;
@property NSTimeInterval minimumPressDuration;
@property CGFloat allowableMovement;
@end

@interface NSMagnificationGestureRecognizer : NSGestureRecognizer
@property CGFloat magnification;
@end

@interface NSRotationGestureRecognizer : NSGestureRecognizer
@property CGFloat rotation;
@property CGFloat rotationInDegrees;
@end

@interface NSView (ATOSXFillinsGestures)
@property (copy) NSArray *gestureRecognizers;
- (void)addGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer;
- (void)removeGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer;
@end
