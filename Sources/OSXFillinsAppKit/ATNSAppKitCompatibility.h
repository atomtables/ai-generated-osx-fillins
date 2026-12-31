#import <AppKit/AppKit.h>

#import "ATNSGeometryCompatibility.h"

APPKIT_EXTERN NSString * const NSAppearanceNameVibrantDark;
APPKIT_EXTERN NSString * const NSAppearanceNameVibrantLight;

APPKIT_EXTERN const CGFloat NSFontWeightUltraLight;
APPKIT_EXTERN const CGFloat NSFontWeightThin;
APPKIT_EXTERN const CGFloat NSFontWeightLight;
APPKIT_EXTERN const CGFloat NSFontWeightRegular;
APPKIT_EXTERN const CGFloat NSFontWeightMedium;
APPKIT_EXTERN const CGFloat NSFontWeightSemibold;
APPKIT_EXTERN const CGFloat NSFontWeightBold;
APPKIT_EXTERN const CGFloat NSFontWeightHeavy;
APPKIT_EXTERN const CGFloat NSFontWeightBlack;

APPKIT_EXTERN const CGFloat NSFontWidthCondensed;
APPKIT_EXTERN const CGFloat NSFontWidthStandard;
APPKIT_EXTERN const CGFloat NSFontWidthExpanded;

APPKIT_EXTERN NSString * const NSImageNameGoLeftSmall;
APPKIT_EXTERN NSString * const NSImageNameGoRightSmall;
APPKIT_EXTERN NSString * const NSPopoverCloseReasonUserInfoKey;
APPKIT_EXTERN NSString * const NSUserActivityDocumentURLKey;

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

@interface NSFont (ATOSXFillins)
+ (NSFont *)systemFontOfSize:(CGFloat)fontSize weight:(CGFloat)weight;
+ (NSFont *)monospacedDigitSystemFontOfSize:(CGFloat)fontSize weight:(CGFloat)weight;
+ (NSFont *)monospacedSystemFontOfSize:(CGFloat)fontSize weight:(CGFloat)weight;
@end

@interface NSAppearance (ATOSXFillins)
@property (readonly) BOOL allowsVibrancy;
@end

@interface NSClipView (ATOSXFillins)
@property NSEdgeInsets contentInsets;
@property BOOL automaticallyAdjustsContentInsets;
@end

@interface NSScrollView (ATOSXFillins)
@property BOOL automaticallyAdjustsContentInsets;
@property NSEdgeInsets contentInsets;
@property NSEdgeInsets scrollerInsets;
@end
