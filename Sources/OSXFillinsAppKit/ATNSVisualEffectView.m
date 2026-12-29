#import "ATNSVisualEffectView.h"

#import "ATNSAppKitCompatibility.h"

@implementation NSView (ATOSXFillinsVibrancy)

- (BOOL)allowsVibrancy
{
    return NO;
}

@end

@implementation NSVisualEffectView

- (instancetype)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self != nil) {
        _material = NSVisualEffectMaterialAppearanceBased;
        _blendingMode = NSVisualEffectBlendingModeBehindWindow;
        _state = NSVisualEffectStateFollowsWindowActiveState;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    self = [super initWithCoder:coder];
    if (self != nil) {
        _material = (NSVisualEffectMaterial)[coder decodeIntegerForKey:@"NSVisualEffectViewMaterial"];
        _blendingMode = (NSVisualEffectBlendingMode)[coder decodeIntegerForKey:@"NSVisualEffectViewBlendingMode"];
        _state = (NSVisualEffectState)[coder decodeIntegerForKey:@"NSVisualEffectViewState"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder
{
    [super encodeWithCoder:coder];
    [coder encodeInteger:_material forKey:@"NSVisualEffectViewMaterial"];
    [coder encodeInteger:_blendingMode forKey:@"NSVisualEffectViewBlendingMode"];
    [coder encodeInteger:_state forKey:@"NSVisualEffectViewState"];
}

- (BOOL)allowsVibrancy
{
    return YES;
}

- (NSBackgroundStyle)interiorBackgroundStyle
{
    if (_material == NSVisualEffectMaterialDark) {
        return NSBackgroundStyleDark;
    }
    return NSBackgroundStyleLight;
}

- (void)setMaterial:(NSVisualEffectMaterial)material
{
    if (_material != material) {
        _material = material;
        [self setNeedsDisplay:YES];
    }
}

- (void)setBlendingMode:(NSVisualEffectBlendingMode)blendingMode
{
    if (_blendingMode != blendingMode) {
        _blendingMode = blendingMode;
        [self setNeedsDisplay:YES];
    }
}

- (void)setState:(NSVisualEffectState)state
{
    if (_state != state) {
        _state = state;
        [self setNeedsDisplay:YES];
    }
}

- (void)drawRect:(NSRect)dirtyRect
{
    /* OS X 10.9 lacks WindowServer CGSWindowBackdrop live blur.
     * Provide an honest translucent material tint fallback. */
    NSColor *fillColor = nil;
    BOOL active = (_state == NSVisualEffectStateActive) ||
                  (_state == NSVisualEffectStateFollowsWindowActiveState &&
                   [[self window] isKeyWindow]);

    switch (_material) {
        case NSVisualEffectMaterialDark:
            fillColor = [NSColor colorWithCalibratedWhite:0.15 alpha:(active ? 0.88 : 0.94)];
            break;
        case NSVisualEffectMaterialTitlebar:
            fillColor = [NSColor colorWithCalibratedWhite:(active ? 0.92 : 0.96) alpha:0.95];
            break;
        case NSVisualEffectMaterialLight:
        case NSVisualEffectMaterialAppearanceBased:
        default:
            fillColor = [NSColor colorWithCalibratedWhite:0.95 alpha:(active ? 0.88 : 0.95)];
            break;
    }

    [fillColor setFill];
    NSRectFillUsingOperation(dirtyRect, NSCompositeSourceOver);
}

@end
