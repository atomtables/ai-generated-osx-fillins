#import <AppKit/AppKit.h>
#import <QuartzCore/CoreImage.h>

/* NSStatusBarButton & NSStatusItem.button */
@interface NSStatusBarButton : NSButton
@end

@interface NSStatusBarButton (ATOSXFillins)
@property (nonatomic) BOOL appearsDisabled;
@end

@interface NSStatusItem (ATOSXFillins)
@property (readonly, strong) NSStatusBarButton *button;
@end

/* NSPathControlItem & NSPathControl additions */
@interface NSPathControlItem : NSObject
@property (copy) NSString *title;
@property (copy) NSAttributedString *attributedTitle;
@property (strong) NSImage *image;
@property (readonly) NSURL *URL;
@end

@interface NSPathControl (ATOSXFillins)
@property (getter=isEditable) BOOL editable;
@property (copy) NSArray *allowedTypes;
@property (copy) NSString *placeholderString;
@property (copy) NSAttributedString *placeholderAttributedString;
@property (readonly) NSPathControlItem *clickedPathItem;
@property (copy) NSArray *pathItems;
@end

/* NSAccessibilityElement & helpers */
@interface NSAccessibilityElement : NSObject
+ (id)accessibilityElementWithRole:(NSString *)role
                             frame:(NSRect)frame
                             label:(NSString *)label
                            parent:(id)parent;
@property NSRect accessibilityFrameInParentSpace;
@property (copy) NSString *accessibilityRole;
@property (copy) NSString *accessibilityLabel;
@property (weak) id accessibilityParent;
@property NSRect accessibilityFrame;
@property (copy) NSArray *accessibilityChildren;
- (void)accessibilityAddChildElement:(NSAccessibilityElement *)childElement;
@end

APPKIT_EXTERN NSRect NSAccessibilityFrameInView(NSView *parentView, NSRect frame);
APPKIT_EXTERN NSPoint NSAccessibilityPointInView(NSView *parentView, NSPoint point);

/* CoreImage 10.10 features & constants */
@interface CIQRCodeFeature : CIFeature
@property (readonly) CGPoint topLeft;
@property (readonly) CGPoint topRight;
@property (readonly) CGPoint bottomLeft;
@property (readonly) CGPoint bottomRight;
@property (readonly) NSString *messageString;
@end

@interface CIRectangleFeature : CIFeature
@property (readonly) CGPoint topLeft;
@property (readonly) CGPoint topRight;
@property (readonly) CGPoint bottomLeft;
@property (readonly) CGPoint bottomRight;
@end

APPKIT_EXTERN NSString * const CIDetectorTypeQRCode;
APPKIT_EXTERN NSString * const CIDetectorTypeRectangle;
APPKIT_EXTERN NSString * const CIFeatureTypeRectangle;
APPKIT_EXTERN NSString * const CIDetectorAspectRatio;
APPKIT_EXTERN NSString * const CIDetectorFocalLength;
APPKIT_EXTERN NSString * const kCIImageAutoAdjustCrop;
APPKIT_EXTERN NSString * const kCIImageAutoAdjustLevel;
APPKIT_EXTERN NSString * const kCIInputColorNoiseReductionAmountKey;
APPKIT_EXTERN NSString * const kCIInputEnableVendorLensCorrectionKey;
APPKIT_EXTERN NSString * const kCIInputLuminanceNoiseReductionAmountKey;
APPKIT_EXTERN NSString * const kCIInputNoiseReductionContrastAmountKey;
APPKIT_EXTERN NSString * const kCIInputNoiseReductionDetailAmountKey;
APPKIT_EXTERN NSString * const kCIInputNoiseReductionSharpnessAmountKey;
