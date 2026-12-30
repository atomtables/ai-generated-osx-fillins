#import "ATNSStatusBarAndPathAndAccessibility.h"

#import <objc/runtime.h>

/* CoreImage constants */
NSString * const CIDetectorTypeQRCode                   = @"CIDetectorTypeQRCode";
NSString * const CIDetectorTypeRectangle                = @"CIDetectorTypeRectangle";
NSString * const CIFeatureTypeRectangle                 = @"CIFeatureTypeRectangle";
NSString * const CIDetectorAspectRatio                  = @"CIDetectorAspectRatio";
NSString * const CIDetectorFocalLength                  = @"CIDetectorFocalLength";
NSString * const kCIImageAutoAdjustCrop                 = @"CIDetectorAutoAdjustCrop";
NSString * const kCIImageAutoAdjustLevel                = @"CIDetectorAutoAdjustLevel";
NSString * const kCIInputColorNoiseReductionAmountKey   = @"inputColorNoiseReductionAmount";
NSString * const kCIInputEnableVendorLensCorrectionKey  = @"inputEnableVendorLensCorrection";
NSString * const kCIInputLuminanceNoiseReductionAmountKey = @"inputLuminanceNoiseReductionAmount";
NSString * const kCIInputNoiseReductionContrastAmountKey  = @"inputNoiseReductionContrastAmount";
NSString * const kCIInputNoiseReductionDetailAmountKey    = @"inputNoiseReductionDetailAmount";
NSString * const kCIInputNoiseReductionSharpnessAmountKey = @"inputNoiseReductionSharpnessAmount";

/* NSStatusBarButton & NSStatusItem.button */

static char ATNSStatusBarButtonAppearsDisabledKey;

@implementation NSStatusBarButton (ATOSXFillins)

- (BOOL)appearsDisabled
{
    NSNumber *val = objc_getAssociatedObject(self, &ATNSStatusBarButtonAppearsDisabledKey);
    return val != nil && [val boolValue];
}

- (void)setAppearsDisabled:(BOOL)appearsDisabled
{
    objc_setAssociatedObject(self, &ATNSStatusBarButtonAppearsDisabledKey, @(appearsDisabled), OBJC_ASSOCIATION_RETAIN);
    [self setAlphaValue:appearsDisabled ? 0.45 : 1.0];
}

@end

static char ATNSStatusItemButtonKey;

@implementation NSStatusItem (ATOSXFillins)

- (NSStatusBarButton *)button
{
    NSStatusBarButton *button = objc_getAssociatedObject(self, &ATNSStatusItemButtonKey);
    if (button == nil) {
        CGFloat height = [[self statusBar] thickness];
        if (height <= 0.0) height = 22.0;
        CGFloat width = MAX(height, 36.0);
        Class btnClass = NSClassFromString(@"NSStatusBarButton") ?: [NSButton class];
        button = [[btnClass alloc] initWithFrame:NSMakeRect(0.0, 0.0, width, height)];
        [button setBezelStyle:NSTexturedRoundedBezelStyle];
        [button setBordered:NO];
        [button setTarget:self];
        [button setAction:@selector(ATStatusBarButtonClicked:)];
        objc_setAssociatedObject(self, &ATNSStatusItemButtonKey, button, OBJC_ASSOCIATION_RETAIN);
        [self setView:button];
    }
    return button;
}

- (void)ATStatusBarButtonClicked:(__unused id)sender
{
    NSMenu *menu = [self menu];
    if (menu != nil) {
        [self popUpStatusItemMenu:menu];
    }
}

@end

/* NSPathControlItem & NSPathControl */

@interface NSPathControlItem ()
@property (readwrite, strong) NSURL *URL;
@end

@implementation NSPathControlItem
@end

static char ATNSPathControlEditableKey;
static char ATNSPathControlAllowedTypesKey;
static char ATNSPathControlPlaceholderKey;
static char ATNSPathControlPlaceholderAttrKey;

@implementation NSPathControl (ATOSXFillins)

- (BOOL)isEditable
{
    NSNumber *val = objc_getAssociatedObject(self, &ATNSPathControlEditableKey);
    return val != nil && [val boolValue];
}

- (void)setEditable:(BOOL)editable
{
    objc_setAssociatedObject(self, &ATNSPathControlEditableKey, @(editable), OBJC_ASSOCIATION_RETAIN);
}

- (NSArray *)allowedTypes
{
    return objc_getAssociatedObject(self, &ATNSPathControlAllowedTypesKey);
}

- (void)setAllowedTypes:(NSArray *)allowedTypes
{
    objc_setAssociatedObject(self, &ATNSPathControlAllowedTypesKey, allowedTypes, OBJC_ASSOCIATION_COPY);
}

- (NSString *)placeholderString
{
    return objc_getAssociatedObject(self, &ATNSPathControlPlaceholderKey);
}

- (void)setPlaceholderString:(NSString *)placeholderString
{
    objc_setAssociatedObject(self, &ATNSPathControlPlaceholderKey, placeholderString, OBJC_ASSOCIATION_COPY);
}

- (NSAttributedString *)placeholderAttributedString
{
    return objc_getAssociatedObject(self, &ATNSPathControlPlaceholderAttrKey);
}

- (void)setPlaceholderAttributedString:(NSAttributedString *)placeholderAttributedString
{
    objc_setAssociatedObject(self, &ATNSPathControlPlaceholderAttrKey, placeholderAttributedString, OBJC_ASSOCIATION_COPY);
}

- (NSPathControlItem *)clickedPathItem
{
    NSPathComponentCell *cell = [self clickedPathComponentCell];
    if (cell == nil) {
        return nil;
    }
    NSPathControlItem *item = [[NSPathControlItem alloc] init];
    item.title = [cell title];
    item.image = [cell image];
    item.URL = [cell URL];
    return item;
}

- (NSArray *)pathItems
{
    NSArray *cells = [self pathComponentCells];
    NSMutableArray *items = [NSMutableArray arrayWithCapacity:[cells count]];
    for (NSPathComponentCell *cell in cells) {
        NSPathControlItem *item = [[NSPathControlItem alloc] init];
        item.title = [cell title];
        item.image = [cell image];
        item.URL = [cell URL];
        [items addObject:item];
    }
    return items;
}

- (void)setPathItems:(NSArray *)pathItems
{
    NSMutableArray *cells = [NSMutableArray arrayWithCapacity:[pathItems count]];
    for (NSPathControlItem *item in pathItems) {
        NSPathComponentCell *cell = [[NSPathComponentCell alloc] init];
        [cell setTitle:[item title]];
        [cell setImage:[item image]];
        [cell setURL:[item URL]];
        [cells addObject:cell];
    }
    [self setPathComponentCells:cells];
}

@end

/* NSAccessibilityElement */

@interface NSAccessibilityElement ()
@property (nonatomic, strong) NSMutableArray *mutableChildren;
@end

@implementation NSAccessibilityElement

+ (id)accessibilityElementWithRole:(NSString *)role
                             frame:(NSRect)frame
                             label:(NSString *)label
                            parent:(id)parent
{
    NSAccessibilityElement *element = [[self alloc] init];
    element.accessibilityRole = role;
    element.accessibilityFrame = frame;
    element.accessibilityLabel = label;
    element.accessibilityParent = parent;
    return element;
}

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _mutableChildren = [NSMutableArray array];
    }
    return self;
}

- (NSArray *)accessibilityChildren
{
    return [_mutableChildren copy];
}

- (void)setAccessibilityChildren:(NSArray *)accessibilityChildren
{
    [_mutableChildren removeAllObjects];
    if (accessibilityChildren != nil) {
        [_mutableChildren addObjectsFromArray:accessibilityChildren];
    }
}

- (void)accessibilityAddChildElement:(NSAccessibilityElement *)childElement
{
    if (childElement != nil) {
        childElement.accessibilityParent = self;
        [_mutableChildren addObject:childElement];
    }
}

- (BOOL)accessibilityIsIgnored
{
    return NO;
}

- (NSArray *)accessibilityAttributeNames
{
    return @[
        NSAccessibilityRoleAttribute,
        NSAccessibilityParentAttribute,
        NSAccessibilityChildrenAttribute,
        NSAccessibilityTitleAttribute,
        NSAccessibilityPositionAttribute,
        NSAccessibilitySizeAttribute,
    ];
}

- (id)accessibilityAttributeValue:(NSString *)attribute
{
    if ([attribute isEqualToString:NSAccessibilityRoleAttribute])     return _accessibilityRole;
    if ([attribute isEqualToString:NSAccessibilityParentAttribute])   return _accessibilityParent;
    if ([attribute isEqualToString:NSAccessibilityChildrenAttribute]) return [self accessibilityChildren];
    if ([attribute isEqualToString:NSAccessibilityTitleAttribute])    return _accessibilityLabel;
    if ([attribute isEqualToString:NSAccessibilityPositionAttribute]) return [NSValue valueWithPoint:_accessibilityFrame.origin];
    if ([attribute isEqualToString:NSAccessibilitySizeAttribute])     return [NSValue valueWithSize:_accessibilityFrame.size];
    return nil;
}

@end

NSRect NSAccessibilityFrameInView(NSView *parentView, NSRect frame)
{
    if (parentView == nil) {
        return frame;
    }
    NSRect windowRect = [parentView convertRect:frame toView:nil];
    NSWindow *window = [parentView window];
    return window != nil ? [window convertRectToScreen:windowRect] : windowRect;
}

NSPoint NSAccessibilityPointInView(NSView *parentView, NSPoint point)
{
    if (parentView == nil) {
        return point;
    }
    NSPoint windowPoint = [parentView convertPoint:point toView:nil];
    NSWindow *window = [parentView window];
    if (window != nil) {
        return [window convertRectToScreen:NSMakeRect(windowPoint.x, windowPoint.y, 0.0, 0.0)].origin;
    }
    return windowPoint;
}

/* CoreImage features */

@implementation CIQRCodeFeature
- (NSString *)type { return @"CIFeatureTypeQRCode"; }
@end

@implementation CIRectangleFeature
- (NSString *)type { return CIFeatureTypeRectangle; }
@end
