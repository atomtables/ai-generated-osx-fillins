#include "ATCoreTextAndGraphicsCompatibility.h"

#include <math.h>
#include <pthread.h>
#include <stdlib.h>

/* CoreText constants */
const CFStringRef kCTRubyAnnotationAttributeName = CFSTR("CTRubyAnnotation");
const CFStringRef kCTFontOpenTypeFeatureTag      = CFSTR("CTFeatureOpenTypeTag");
const CFStringRef kCTFontOpenTypeFeatureValue    = CFSTR("CTFeatureOpenTypeValue");
const CFStringRef kCTFontTrackAttribute          = CFSTR("NSCTFontTrackAttribute");
const CFStringRef kCTFontUIFontDesignDefault     = CFSTR("CTFontUIFontDesignDefault");
const CFStringRef kCTFontUIFontDesignTrait       = CFSTR("NSCTFontUIFontDesignTrait");

const CGFloat kCTFontWeightUltraLight = -0.8;
const CGFloat kCTFontWeightThin       = -0.6;
const CGFloat kCTFontWeightLight      = -0.4;
const CGFloat kCTFontWeightRegular    =  0.0;
const CGFloat kCTFontWeightMedium     =  0.23;
const CGFloat kCTFontWeightSemibold   =  0.3;
const CGFloat kCTFontWeightBold       =  0.4;
const CGFloat kCTFontWeightHeavy      =  0.56;
const CGFloat kCTFontWeightBlack      =  0.62;

const CGFloat kCTFontWidthCondensed = -0.2;
const CGFloat kCTFontWidthStandard  =  0.0;
const CGFloat kCTFontWidthExpanded  =  0.2;

/* ImageIO constants */
const CFStringRef kCGImageDestinationImageMaxPixelSize = CFSTR("kCGImageDestinationImageMaxPixelSize");
const CFStringRef kCGImageDestinationEmbedThumbnail    = CFSTR("kCGImageDestinationEmbedThumbnail");
const CFStringRef kCGImageDestinationICCProfile        = CFSTR("kCGImageDestinationICCProfile");
const CFStringRef kCGImageMetadataShouldExcludeGPS     = CFSTR("kCGImageMetadataShouldExcludeGPS");
const CFStringRef kCGImagePropertyMakerAppleDictionary = CFSTR("{MakerApple}");
const CFStringRef kCGImagePropertyAPNGLoopCount        = CFSTR("LoopCount");
const CFStringRef kCGImagePropertyAPNGDelayTime        = CFSTR("DelayTime");
const CFStringRef kCGImagePropertyAPNGUnclampedDelayTime = CFSTR("UnclampedDelayTime");
const CFStringRef kCGImagePropertyGPSHPositioningError = CFSTR("HPositioningError");
const CFStringRef kCGImageProperty8BIMVersion          = CFSTR("Version");
const CFStringRef kCGImagePropertyPNGCompressionFilter = CFSTR("CompressionFilter");

/* CTRubyAnnotation implementation using a retained CFDictionary-backed struct.
 * Because 10.9 CoreFoundation does not expose _CFRuntimeRegisterClass publicly,
 * we expose a unique synthetic CFTypeID (using CFDictionaryGetTypeID() for CF
 * lifetime safety) or manage objects with explicit CFRetain/CFRelease? Wait:
 * calling CFRelease on a non-CF object crashes! So back it directly with a
 * CFMutableDictionaryRef cast to CTRubyAnnotationRef — 100% CFRetain/CFRelease safe! */
static const CFStringRef kATRubyAlignmentKey  = CFSTR("_ATRubyAlignment");
static const CFStringRef kATRubyOverhangKey   = CFSTR("_ATRubyOverhang");
static const CFStringRef kATRubySizeFactorKey = CFSTR("_ATRubySizeFactor");
static const CFStringRef kATRubyTextsKey      = CFSTR("_ATRubyTexts");

CFTypeID CTRubyAnnotationGetTypeID(void)
{
    return CFDictionaryGetTypeID();
}

CTRubyAnnotationRef CTRubyAnnotationCreate(CTRubyAlignment alignment,
                                           CTRubyOverhang overhang,
                                           CGFloat sizeFactor,
                                           CFStringRef text[kCTRubyPositionCount])
{
    CFMutableDictionaryRef dict = CFDictionaryCreateMutable(kCFAllocatorDefault,
                                                            4,
                                                            &kCFTypeDictionaryKeyCallBacks,
                                                            &kCFTypeDictionaryValueCallBacks);
    if (dict == NULL) {
        return NULL;
    }

    int32_t alignVal = (int32_t)alignment;
    int32_t overVal = (int32_t)overhang;
    double sizeVal = (double)sizeFactor;

    CFNumberRef alignNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt32Type, &alignVal);
    CFNumberRef overNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt32Type, &overVal);
    CFNumberRef sizeNum = CFNumberCreate(kCFAllocatorDefault, kCFNumberDoubleType, &sizeVal);
    CFMutableArrayRef texts = CFArrayCreateMutable(kCFAllocatorDefault,
                                                   kCTRubyPositionCount,
                                                   &kCFTypeArrayCallBacks);

    for (CFIndex i = 0; i < kCTRubyPositionCount; i++) {
        CFTypeRef val = (text != NULL && text[i] != NULL) ? (CFTypeRef)text[i] : (CFTypeRef)kCFNull;
        CFArrayAppendValue(texts, val);
    }

    CFDictionarySetValue(dict, kATRubyAlignmentKey, alignNum);
    CFDictionarySetValue(dict, kATRubyOverhangKey, overNum);
    CFDictionarySetValue(dict, kATRubySizeFactorKey, sizeNum);
    CFDictionarySetValue(dict, kATRubyTextsKey, texts);

    CFRelease(alignNum);
    CFRelease(overNum);
    CFRelease(sizeNum);
    CFRelease(texts);

    return (CTRubyAnnotationRef)dict;
}

CTRubyAnnotationRef CTRubyAnnotationCreateCopy(CTRubyAnnotationRef rubyAnnotation)
{
    if (rubyAnnotation == NULL) {
        return NULL;
    }
    return (CTRubyAnnotationRef)CFDictionaryCreateCopy(kCFAllocatorDefault,
                                                       (CFDictionaryRef)rubyAnnotation);
}

CTRubyAlignment CTRubyAnnotationGetAlignment(CTRubyAnnotationRef rubyAnnotation)
{
    if (rubyAnnotation == NULL) {
        return kCTRubyAlignmentInvalid;
    }
    CFNumberRef num = (CFNumberRef)CFDictionaryGetValue((CFDictionaryRef)rubyAnnotation,
                                                        kATRubyAlignmentKey);
    int32_t value = (int32_t)kCTRubyAlignmentInvalid;
    if (num != NULL) {
        CFNumberGetValue(num, kCFNumberSInt32Type, &value);
    }
    return (CTRubyAlignment)value;
}

CTRubyOverhang CTRubyAnnotationGetOverhang(CTRubyAnnotationRef rubyAnnotation)
{
    if (rubyAnnotation == NULL) {
        return kCTRubyOverhangInvalid;
    }
    CFNumberRef num = (CFNumberRef)CFDictionaryGetValue((CFDictionaryRef)rubyAnnotation,
                                                        kATRubyOverhangKey);
    int32_t value = (int32_t)kCTRubyOverhangInvalid;
    if (num != NULL) {
        CFNumberGetValue(num, kCFNumberSInt32Type, &value);
    }
    return (CTRubyOverhang)value;
}

CGFloat CTRubyAnnotationGetSizeFactor(CTRubyAnnotationRef rubyAnnotation)
{
    if (rubyAnnotation == NULL) {
        return 0.0;
    }
    CFNumberRef num = (CFNumberRef)CFDictionaryGetValue((CFDictionaryRef)rubyAnnotation,
                                                        kATRubySizeFactorKey);
    double value = 0.0;
    if (num != NULL) {
        CFNumberGetValue(num, kCFNumberDoubleType, &value);
    }
    return (CGFloat)value;
}

CFStringRef CTRubyAnnotationGetTextForPosition(CTRubyAnnotationRef rubyAnnotation,
                                               CTRubyPosition position)
{
    if (rubyAnnotation == NULL || position >= kCTRubyPositionCount) {
        return NULL;
    }
    CFArrayRef texts = (CFArrayRef)CFDictionaryGetValue((CFDictionaryRef)rubyAnnotation,
                                                        kATRubyTextsKey);
    if (texts == NULL || (CFIndex)position >= CFArrayGetCount(texts)) {
        return NULL;
    }
    CFTypeRef val = CFArrayGetValueAtIndex(texts, (CFIndex)position);
    if (val == NULL || val == kCFNull) {
        return NULL;
    }
    return (CFStringRef)val;
}

CTFontDescriptorRef CTFontDescriptorCreateWithTextStyle(CFStringRef style,
                                                        CFStringRef sizeCategory,
                                                        CFStringRef language)
{
    (void)sizeCategory;
    (void)language;
    CGFloat size = 13.0;
    if (style != NULL) {
        if (CFStringFind(style, CFSTR("Headline"), 0).location != kCFNotFound) {
            size = 15.0;
        } else if (CFStringFind(style, CFSTR("Subhead"), 0).location != kCFNotFound) {
            size = 13.0;
        } else if (CFStringFind(style, CFSTR("Footnote"), 0).location != kCFNotFound ||
                   CFStringFind(style, CFSTR("Caption"), 0).location != kCFNotFound) {
            size = 11.0;
        }
    }
    return CTFontDescriptorCreateWithNameAndSize(CFSTR("Helvetica Neue"), size);
}

/* CoreGraphics utilities */
bool CGAffineTransformIsSingular(CGAffineTransform t)
{
    CGFloat det = t.a * t.d - t.b * t.c;
    return fabs((double)det) <= 1e-12;
}

void CGCFArrayApplyBlock(CFArrayRef array, void (^block)(const void *value, CFIndex index, bool *stop))
{
    if (array == NULL || block == NULL) {
        return;
    }
    CFIndex count = CFArrayGetCount(array);
    bool stop = false;
    for (CFIndex i = 0; i < count && !stop; i++) {
        block(CFArrayGetValueAtIndex(array, i), i, &stop);
    }
}

typedef struct ATDictApplyCtx {
    void (^block)(const void *key, const void *value, bool *stop);
    bool stop;
} ATDictApplyCtx;

static void ATDictApplier(const void *key, const void *value, void *context)
{
    ATDictApplyCtx *ctx = (ATDictApplyCtx *)context;
    if (!ctx->stop) {
        ctx->block(key, value, &ctx->stop);
    }
}

void CGCFDictionaryApplyBlock(CFDictionaryRef dict, void (^block)(const void *key, const void *value, bool *stop))
{
    if (dict == NULL || block == NULL) {
        return;
    }
    ATDictApplyCtx ctx = { block, false };
    CFDictionaryApplyFunction(dict, ATDictApplier, &ctx);
}

bool CGCFDictionaryGetBooleanWithDefault(CFDictionaryRef dict, CFStringRef key, bool defaultValue)
{
    if (dict == NULL || key == NULL) {
        return defaultValue;
    }
    CFTypeRef val = CFDictionaryGetValue(dict, key);
    if (val == NULL) {
        return defaultValue;
    }
    if (CFGetTypeID(val) == CFBooleanGetTypeID()) {
        return CFBooleanGetValue((CFBooleanRef)val);
    }
    if (CFGetTypeID(val) == CFNumberGetTypeID()) {
        int n = 0;
        if (CFNumberGetValue((CFNumberRef)val, kCFNumberIntType, &n)) {
            return n != 0;
        }
    }
    return defaultValue;
}

double CGCFDictionaryGetFloatWithDefault(CFDictionaryRef dict, CFStringRef key, double defaultValue)
{
    if (dict == NULL || key == NULL) {
        return defaultValue;
    }
    CFTypeRef val = CFDictionaryGetValue(dict, key);
    if (val != NULL && CFGetTypeID(val) == CFNumberGetTypeID()) {
        double d = defaultValue;
        if (CFNumberGetValue((CFNumberRef)val, kCFNumberDoubleType, &d)) {
            return d;
        }
    }
    return defaultValue;
}

CFIndex CGCFDictionaryGetIntegerWithDefault(CFDictionaryRef dict, CFStringRef key, CFIndex defaultValue)
{
    if (dict == NULL || key == NULL) {
        return defaultValue;
    }
    CFTypeRef val = CFDictionaryGetValue(dict, key);
    if (val != NULL && CFGetTypeID(val) == CFNumberGetTypeID()) {
        CFIndex n = defaultValue;
        if (CFNumberGetValue((CFNumberRef)val, kCFNumberCFIndexType, &n)) {
            return n;
        }
    }
    return defaultValue;
}

const CFStringRef kCGSSessionOnConsoleKey = CFSTR("kCGSSessionOnConsoleKey");
