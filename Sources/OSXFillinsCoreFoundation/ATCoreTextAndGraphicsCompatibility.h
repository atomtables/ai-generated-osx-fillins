#ifndef AT_CORETEXT_AND_GRAPHICS_COMPATIBILITY_H
#define AT_CORETEXT_AND_GRAPHICS_COMPATIBILITY_H

#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreText/CoreText.h>
#include <stdbool.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

/* OS X 10.10 <CoreText/CTRubyAnnotation.h> */
typedef const struct __CTRubyAnnotation *CTRubyAnnotationRef;

typedef CF_ENUM(uint8_t, CTRubyAlignment) {
    kCTRubyAlignmentInvalid          = (uint8_t)-1,
    kCTRubyAlignmentAuto             = 0,
    kCTRubyAlignmentStart            = 1,
    kCTRubyAlignmentCenter           = 2,
    kCTRubyAlignmentEnd              = 3,
    kCTRubyAlignmentDistributeLetter = 4,
    kCTRubyAlignmentDistributeSpace  = 5,
    kCTRubyAlignmentLineEdge         = 6,
};

typedef CF_ENUM(uint8_t, CTRubyOverhang) {
    kCTRubyOverhangInvalid = (uint8_t)-1,
    kCTRubyOverhangAuto    = 0,
    kCTRubyOverhangStart   = 1,
    kCTRubyOverhangEnd     = 2,
    kCTRubyOverhangNone    = 3,
};

typedef CF_ENUM(uint8_t, CTRubyPosition) {
    kCTRubyPositionBefore         = 0,
    kCTRubyPositionAfter          = 1,
    kCTRubyPositionInterCharacter = 2,
    kCTRubyPositionInline         = 3,
    kCTRubyPositionCount,
};

CFTypeID CTRubyAnnotationGetTypeID(void);
CTRubyAnnotationRef CTRubyAnnotationCreate(CTRubyAlignment alignment,
                                           CTRubyOverhang overhang,
                                           CGFloat sizeFactor,
                                           CFStringRef text[kCTRubyPositionCount]);
CTRubyAnnotationRef CTRubyAnnotationCreateCopy(CTRubyAnnotationRef rubyAnnotation);
CTRubyAlignment CTRubyAnnotationGetAlignment(CTRubyAnnotationRef rubyAnnotation);
CTRubyOverhang CTRubyAnnotationGetOverhang(CTRubyAnnotationRef rubyAnnotation);
CGFloat CTRubyAnnotationGetSizeFactor(CTRubyAnnotationRef rubyAnnotation);
CFStringRef CTRubyAnnotationGetTextForPosition(CTRubyAnnotationRef rubyAnnotation,
                                               CTRubyPosition position);

extern const CFStringRef kCTRubyAnnotationAttributeName;
extern const CFStringRef kCTFontOpenTypeFeatureTag;
extern const CFStringRef kCTFontOpenTypeFeatureValue;
extern const CFStringRef kCTFontTrackAttribute;
extern const CFStringRef kCTFontUIFontDesignDefault;
extern const CFStringRef kCTFontUIFontDesignTrait;

extern const CGFloat kCTFontWeightUltraLight;
extern const CGFloat kCTFontWeightThin;
extern const CGFloat kCTFontWeightLight;
extern const CGFloat kCTFontWeightRegular;
extern const CGFloat kCTFontWeightMedium;
extern const CGFloat kCTFontWeightSemibold;
extern const CGFloat kCTFontWeightBold;
extern const CGFloat kCTFontWeightHeavy;
extern const CGFloat kCTFontWeightBlack;

extern const CGFloat kCTFontWidthCondensed;
extern const CGFloat kCTFontWidthStandard;
extern const CGFloat kCTFontWidthExpanded;

CTFontDescriptorRef CTFontDescriptorCreateWithTextStyle(CFStringRef style,
                                                        CFStringRef sizeCategory,
                                                        CFStringRef language);

/* CoreGraphics 10.10 utility SPIs */
extern const CFStringRef kCGSSessionOnConsoleKey;
bool CGAffineTransformIsSingular(CGAffineTransform t);
void CGCFArrayApplyBlock(CFArrayRef array, void (^block)(const void *value, CFIndex index, bool *stop));
void CGCFDictionaryApplyBlock(CFDictionaryRef dict, void (^block)(const void *key, const void *value, bool *stop));
bool CGCFDictionaryGetBooleanWithDefault(CFDictionaryRef dict, CFStringRef key, bool defaultValue);
double CGCFDictionaryGetFloatWithDefault(CFDictionaryRef dict, CFStringRef key, double defaultValue);
CFIndex CGCFDictionaryGetIntegerWithDefault(CFDictionaryRef dict, CFStringRef key, CFIndex defaultValue);

/* ImageIO 10.10 public constants */
extern const CFStringRef kCGImageDestinationImageMaxPixelSize;
extern const CFStringRef kCGImageDestinationEmbedThumbnail;
extern const CFStringRef kCGImageDestinationICCProfile;
extern const CFStringRef kCGImageMetadataShouldExcludeGPS;
extern const CFStringRef kCGImagePropertyMakerAppleDictionary;
extern const CFStringRef kCGImagePropertyAPNGLoopCount;
extern const CFStringRef kCGImagePropertyAPNGDelayTime;
extern const CFStringRef kCGImagePropertyAPNGUnclampedDelayTime;
extern const CFStringRef kCGImagePropertyGPSHPositioningError;
extern const CFStringRef kCGImageProperty8BIMVersion;
extern const CFStringRef kCGImagePropertyPNGCompressionFilter;

#if defined(__cplusplus)
}
#endif

#endif /* AT_CORETEXT_AND_GRAPHICS_COMPATIBILITY_H */
