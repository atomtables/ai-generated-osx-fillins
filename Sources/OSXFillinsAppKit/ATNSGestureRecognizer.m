#import "ATNSGestureRecognizer.h"

#import "ATRuntimeSupport.h"
#import <objc/runtime.h>

static char ATNSViewGestureRecognizersKey;

@interface NSGestureRecognizer ()
@property (readwrite) NSGestureRecognizerState state;
@property (readwrite, weak) NSView *view;
@property (nonatomic) NSPoint lastLocationInWindow;
@end

@implementation NSGestureRecognizer

- (instancetype)init
{
    return [self initWithTarget:nil action:NULL];
}

- (instancetype)initWithTarget:(id)target action:(SEL)action
{
    self = [super init];
    if (self != nil) {
        _target = target;
        _action = action;
        _enabled = YES;
        _state = NSGestureRecognizerStatePossible;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    self = [self initWithTarget:nil action:NULL];
    if (self != nil) {
        _enabled = [coder containsValueForKey:@"NSGestureRecognizerEnabled"]
            ? [coder decodeBoolForKey:@"NSGestureRecognizerEnabled"]
            : YES;
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder
{
    [coder encodeBool:_enabled forKey:@"NSGestureRecognizerEnabled"];
}

- (NSPoint)locationInView:(NSView *)view
{
    if (view == nil) {
        return _lastLocationInWindow;
    }
    return [view convertPoint:_lastLocationInWindow fromView:nil];
}

- (void)reset
{
    _state = NSGestureRecognizerStatePossible;
}

- (BOOL)canPreventGestureRecognizer:(NSGestureRecognizer *)preventedGestureRecognizer
{
    (void)preventedGestureRecognizer;
    return YES;
}

- (BOOL)canBePreventedByGestureRecognizer:(NSGestureRecognizer *)preventingGestureRecognizer
{
    (void)preventingGestureRecognizer;
    return YES;
}

- (BOOL)shouldRequireFailureOfGestureRecognizer:(NSGestureRecognizer *)otherGestureRecognizer
{
    (void)otherGestureRecognizer;
    return NO;
}

- (BOOL)shouldBeRequiredToFailByGestureRecognizer:(NSGestureRecognizer *)otherGestureRecognizer
{
    (void)otherGestureRecognizer;
    return NO;
}

- (void)ATSendAction
{
    if (_enabled && _target != nil && _action != NULL) {
        [NSApp sendAction:_action to:_target from:self];
    }
}

- (void)mouseDown:(NSEvent *)event         { _lastLocationInWindow = [event locationInWindow]; }
- (void)rightMouseDown:(NSEvent *)event    { _lastLocationInWindow = [event locationInWindow]; }
- (void)otherMouseDown:(NSEvent *)event    { _lastLocationInWindow = [event locationInWindow]; }
- (void)mouseUp:(NSEvent *)event           { _lastLocationInWindow = [event locationInWindow]; }
- (void)rightMouseUp:(NSEvent *)event      { _lastLocationInWindow = [event locationInWindow]; }
- (void)otherMouseUp:(NSEvent *)event      { _lastLocationInWindow = [event locationInWindow]; }
- (void)mouseDragged:(NSEvent *)event      { _lastLocationInWindow = [event locationInWindow]; }
- (void)rightMouseDragged:(NSEvent *)event { _lastLocationInWindow = [event locationInWindow]; }
- (void)otherMouseDragged:(NSEvent *)event { _lastLocationInWindow = [event locationInWindow]; }
- (void)keyDown:(NSEvent *)event           { (void)event; }
- (void)keyUp:(NSEvent *)event             { (void)event; }
- (void)flagsChanged:(NSEvent *)event      { (void)event; }
- (void)magnifyWithEvent:(NSEvent *)event  { _lastLocationInWindow = [event locationInWindow]; }
- (void)rotateWithEvent:(NSEvent *)event   { _lastLocationInWindow = [event locationInWindow]; }

@end

@implementation NSClickGestureRecognizer

- (instancetype)initWithTarget:(id)target action:(SEL)action
{
    self = [super initWithTarget:target action:action];
    if (self != nil) {
        _buttonMask = 0x1;
        _numberOfClicksRequired = 1;
    }
    return self;
}

- (void)mouseUp:(NSEvent *)event
{
    [super mouseUp:event];
    if ((_buttonMask & 0x1) && [event clickCount] >= _numberOfClicksRequired) {
        self.state = NSGestureRecognizerStateEnded;
        [self ATSendAction];
        [self reset];
    }
}

- (void)rightMouseUp:(NSEvent *)event
{
    [super rightMouseUp:event];
    if ((_buttonMask & 0x2) && [event clickCount] >= _numberOfClicksRequired) {
        self.state = NSGestureRecognizerStateEnded;
        [self ATSendAction];
        [self reset];
    }
}

@end

@interface NSPanGestureRecognizer ()
@property (nonatomic) NSPoint originInWindow;
@property (nonatomic) NSPoint currentTranslation;
@end

@implementation NSPanGestureRecognizer

- (instancetype)initWithTarget:(id)target action:(SEL)action
{
    self = [super initWithTarget:target action:action];
    if (self != nil) {
        _buttonMask = 0x1;
    }
    return self;
}

- (NSPoint)translationInView:(NSView *)view
{
    (void)view;
    return _currentTranslation;
}

- (void)setTranslation:(NSPoint)translation inView:(NSView *)view
{
    (void)view;
    _currentTranslation = translation;
}

- (NSPoint)velocityInView:(NSView *)view
{
    (void)view;
    return NSZeroPoint;
}

- (void)mouseDown:(NSEvent *)event
{
    [super mouseDown:event];
    _originInWindow = [event locationInWindow];
    _currentTranslation = NSZeroPoint;
    self.state = NSGestureRecognizerStatePossible;
}

- (void)mouseDragged:(NSEvent *)event
{
    [super mouseDragged:event];
    NSPoint loc = [event locationInWindow];
    _currentTranslation = NSMakePoint(loc.x - _originInWindow.x, loc.y - _originInWindow.y);
    self.state = (self.state == NSGestureRecognizerStatePossible)
        ? NSGestureRecognizerStateBegan
        : NSGestureRecognizerStateChanged;
    [self ATSendAction];
}

- (void)mouseUp:(NSEvent *)event
{
    [super mouseUp:event];
    if (self.state == NSGestureRecognizerStateBegan || self.state == NSGestureRecognizerStateChanged) {
        self.state = NSGestureRecognizerStateEnded;
        [self ATSendAction];
    }
    [self reset];
}

@end

@implementation NSPressGestureRecognizer

- (instancetype)initWithTarget:(id)target action:(SEL)action
{
    self = [super initWithTarget:target action:action];
    if (self != nil) {
        _buttonMask = 0x1;
        _minimumPressDuration = 0.5;
        _allowableMovement = 10.0;
    }
    return self;
}

@end

@implementation NSMagnificationGestureRecognizer

- (void)magnifyWithEvent:(NSEvent *)event
{
    [super magnifyWithEvent:event];
    _magnification += [event magnification];
    self.state = NSGestureRecognizerStateChanged;
    [self ATSendAction];
}

@end

@implementation NSRotationGestureRecognizer

- (CGFloat)rotationInDegrees
{
    return (CGFloat)(_rotation * (180.0 / M_PI));
}

- (void)setRotationInDegrees:(CGFloat)rotationInDegrees
{
    _rotation = (CGFloat)(rotationInDegrees * (M_PI / 180.0));
}

- (void)rotateWithEvent:(NSEvent *)event
{
    [super rotateWithEvent:event];
    self.rotationInDegrees += [event rotation];
    self.state = NSGestureRecognizerStateChanged;
    [self ATSendAction];
}

@end

@implementation NSView (ATOSXFillinsGestures)

- (NSMutableArray *)ATMutableGestureRecognizers
{
    NSMutableArray *recognizers = objc_getAssociatedObject(self, &ATNSViewGestureRecognizersKey);
    if (recognizers == nil) {
        recognizers = [NSMutableArray array];
        objc_setAssociatedObject(self,
                                 &ATNSViewGestureRecognizersKey,
                                 recognizers,
                                 OBJC_ASSOCIATION_RETAIN);
    }
    return recognizers;
}

- (NSArray *)gestureRecognizers
{
    NSArray *recognizers = objc_getAssociatedObject(self, &ATNSViewGestureRecognizersKey);
    return recognizers != nil ? [recognizers copy] : @[];
}

- (void)setGestureRecognizers:(NSArray *)gestureRecognizers
{
    NSMutableArray *existing = [self ATMutableGestureRecognizers];
    for (NSGestureRecognizer *recognizer in existing) {
        recognizer.view = nil;
    }
    [existing removeAllObjects];
    for (NSGestureRecognizer *recognizer in gestureRecognizers) {
        [self addGestureRecognizer:recognizer];
    }
}

- (void)addGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer
{
    if (gestureRecognizer == nil) {
        return;
    }
    NSMutableArray *recognizers = [self ATMutableGestureRecognizers];
    if (![recognizers containsObject:gestureRecognizer]) {
        if (gestureRecognizer.view != nil && gestureRecognizer.view != self) {
            [gestureRecognizer.view removeGestureRecognizer:gestureRecognizer];
        }
        [recognizers addObject:gestureRecognizer];
        gestureRecognizer.view = self;
    }
}

- (void)removeGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer
{
    if (gestureRecognizer == nil) {
        return;
    }
    NSMutableArray *recognizers = objc_getAssociatedObject(self, &ATNSViewGestureRecognizersKey);
    if ([recognizers containsObject:gestureRecognizer]) {
        [recognizers removeObject:gestureRecognizer];
        if (gestureRecognizer.view == self) {
            gestureRecognizer.view = nil;
        }
    }
}

@end

@implementation NSWindow (ATOSXFillinsGestureDispatch)

+ (void)load
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (ATIsRunningPreYosemite()) {
            ATSwizzleInstanceMethod(self, @selector(sendEvent:), @selector(AT_sendEvent:));
        }
    });
}

- (void)AT_dispatchGestureEvent:(NSEvent *)event
{
    NSEventType type = [event type];
    SEL handler = NULL;
    switch (type) {
        case NSLeftMouseDown:     handler = @selector(mouseDown:); break;
        case NSLeftMouseUp:       handler = @selector(mouseUp:); break;
        case NSLeftMouseDragged:  handler = @selector(mouseDragged:); break;
        case NSRightMouseDown:    handler = @selector(rightMouseDown:); break;
        case NSRightMouseUp:      handler = @selector(rightMouseUp:); break;
        case NSRightMouseDragged: handler = @selector(rightMouseDragged:); break;
        case NSEventTypeMagnify:  handler = @selector(magnifyWithEvent:); break;
        case NSEventTypeRotate:   handler = @selector(rotateWithEvent:); break;
        default:                  return;
    }

    NSView *content = [self contentView];
    NSView *hitView = [content hitTest:[event locationInWindow]];
    NSView *cursor = hitView;
    while (cursor != nil) {
        NSArray *recognizers = [cursor gestureRecognizers];
        if ([recognizers count] > 0) {
            for (NSGestureRecognizer *recognizer in recognizers) {
                if (![recognizer isEnabled]) {
                    continue;
                }
                if ([recognizer respondsToSelector:handler]) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
                    [recognizer performSelector:handler withObject:event];
#pragma clang diagnostic pop
                }
            }
        }
        cursor = [cursor superview];
    }
}

- (void)AT_sendEvent:(NSEvent *)event
{
    [self AT_dispatchGestureEvent:event];
    [self AT_sendEvent:event];
}

@end
