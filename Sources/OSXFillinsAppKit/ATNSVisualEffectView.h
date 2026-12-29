#import <AppKit/AppKit.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSVisualEffectMaterial) {
    NSVisualEffectMaterialAppearanceBased = 0,
    NSVisualEffectMaterialLight           = 1,
    NSVisualEffectMaterialDark            = 2,
    NSVisualEffectMaterialTitlebar        = 3,
};

typedef NS_ENUM(NSInteger, NSVisualEffectBlendingMode) {
    NSVisualEffectBlendingModeBehindWindow = 0,
    NSVisualEffectBlendingModeWithinWindow = 1,
};

typedef NS_ENUM(NSInteger, NSVisualEffectState) {
    NSVisualEffectStateFollowsWindowActiveState = 0,
    NSVisualEffectStateActive                   = 1,
    NSVisualEffectStateInactive                 = 2,
};
#endif

@interface NSView (ATOSXFillinsVibrancy)
@property (readonly) BOOL allowsVibrancy;
@end

@interface NSVisualEffectView : NSView
@property (nonatomic) NSVisualEffectMaterial material;
@property (readonly) NSBackgroundStyle interiorBackgroundStyle;
@property (nonatomic) NSVisualEffectBlendingMode blendingMode;
@property (nonatomic) NSVisualEffectState state;
@property (strong) NSImage *maskImage;
@end
