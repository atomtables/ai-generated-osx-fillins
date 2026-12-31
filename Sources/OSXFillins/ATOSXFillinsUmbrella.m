#import <CoreFoundation/CoreFoundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
#import <pthread.h>
#import <sandbox.h>
#import <stdlib.h>
#import <string.h>

extern int sandbox_init_with_parameters(const char *profile,
                                        uint64_t flags,
                                        const char *const parameters[],
                                        char **errorbuf);

NSString * const ATOSXFillinsUmbrellaVersion = @"1.0.0";

#if defined(__APPLE__)

static bool ATUmbrellaParseVersion(const char *str, long *outMajor, long *outMinor, long *outPatch)
{
    if (str == NULL || str[0] == '\0') {
        return false;
    }
    while (*str == ' ' || *str == '\t') {
        str++;
    }
    char *end = NULL;
    long maj = strtol(str, &end, 10);
    if (end == str || maj < 0) {
        return false;
    }
    long min = 0;
    long pat = 0;
    if (*end == '.') {
        const char *p = end + 1;
        min = strtol(p, &end, 10);
        if (end == p || min < 0) {
            return false;
        }
        if (*end == '.') {
            p = end + 1;
            pat = strtol(p, &end, 10);
            if (end == p || pat < 0) {
                return false;
            }
        }
    }
    if (outMajor != NULL) *outMajor = maj;
    if (outMinor != NULL) *outMinor = min;
    if (outPatch != NULL) *outPatch = pat;
    return true;
}

static bool ATShouldClampMinOS(CFTypeRef value)
{
    if (value == NULL || CFGetTypeID(value) != CFStringGetTypeID()) {
        return false;
    }
    char buf[64];
    if (!CFStringGetCString((CFStringRef)value, buf, sizeof(buf), kCFStringEncodingUTF8)) {
        return false;
    }
    long maj = 0, min = 0, pat = 0;
    if (!ATUmbrellaParseVersion(buf, &maj, &min, &pat)) {
        return false;
    }
    if (maj == 10 && min == 10) {
        return true;
    }
    const char *spoof = getenv("OSXFILLINS_SPOOF_OS");
    if (spoof != NULL && spoof[0] != '\0') {
        long sMaj = 0, sMin = 0, sPat = 0;
        if (ATUmbrellaParseVersion(spoof, &sMaj, &sMin, &sPat)) {
            bool above109 = (maj > 10) || (maj == 10 && min > 9);
            bool withinSpoof = (maj < sMaj) ||
                               (maj == sMaj && min < sMin) ||
                               (maj == sMaj && min == sMin && pat <= sPat);
            if (above109 && withinSpoof) {
                return true;
            }
        }
    }
    return false;
}

typedef struct ATClampedDictEntry {
    CFDictionaryRef orig;
    CFDictionaryRef clamped;
    struct ATClampedDictEntry *next;
} ATClampedDictEntry;

static pthread_mutex_t gATInfoDictMutex = PTHREAD_MUTEX_INITIALIZER;
static ATClampedDictEntry *gATClampedDicts = NULL;

static CFDictionaryRef ATInterposedCFBundleGetInfoDictionary(CFBundleRef bundle)
{
    CFDictionaryRef orig = CFBundleGetInfoDictionary(bundle);
    if (bundle == NULL || orig == NULL || bundle != CFBundleGetMainBundle()) {
        return orig;
    }
    CFTypeRef minVer = CFDictionaryGetValue(orig, CFSTR("LSMinimumSystemVersion"));
    if (!ATShouldClampMinOS(minVer)) {
        return orig;
    }

    pthread_mutex_lock(&gATInfoDictMutex);
    for (ATClampedDictEntry *e = gATClampedDicts; e != NULL; e = e->next) {
        if (e->orig == orig) {
            CFDictionaryRef cached = e->clamped;
            pthread_mutex_unlock(&gATInfoDictMutex);
            return cached;
        }
    }
    CFMutableDictionaryRef copy = CFDictionaryCreateMutableCopy(kCFAllocatorDefault, 0, orig);
    if (copy != NULL) {
        CFDictionarySetValue(copy, CFSTR("LSMinimumSystemVersion"), CFSTR("10.9.0"));
        CFDictionaryRemoveValue(copy, CFSTR("LSMinimumProductBuildVersion"));
        ATClampedDictEntry *entry = (ATClampedDictEntry *)malloc(sizeof(*entry));
        if (entry != NULL) {
            entry->orig = orig;
            entry->clamped = copy;
            entry->next = gATClampedDicts;
            gATClampedDicts = entry;
            pthread_mutex_unlock(&gATInfoDictMutex);
            return copy;
        }
        CFRelease(copy);
    }
    pthread_mutex_unlock(&gATInfoDictMutex);
    return orig;
}

static CFTypeRef ATInterposedCFBundleGetValueForInfoDictionaryKey(CFBundleRef bundle, CFStringRef key)
{
    CFTypeRef val = CFBundleGetValueForInfoDictionaryKey(bundle, key);
    if (bundle == NULL || key == NULL || bundle != CFBundleGetMainBundle()) {
        return val;
    }
    if (CFStringCompare(key, CFSTR("LSMinimumSystemVersion"), 0) == kCFCompareEqualTo) {
        if (ATShouldClampMinOS(val)) {
            return CFSTR("10.9.0");
        }
    } else if (CFStringCompare(key, CFSTR("LSMinimumProductBuildVersion"), 0) == kCFCompareEqualTo) {
        CFDictionaryRef orig = CFBundleGetInfoDictionary(bundle);
        if (orig != NULL && ATShouldClampMinOS(CFDictionaryGetValue(orig, CFSTR("LSMinimumSystemVersion")))) {
            return NULL;
        }
    }
    return val;
}

static const char kATSeatbelt1010Preamble[] =
    "\n(when (not (defined? 'sysctl-name))\n"
    "  (define (%at-sb-any% . args) '%at-sb-any%)\n"
    "  (define sysctl-name %at-sb-any%)\n"
    "  (define sysctl-name-prefix %at-sb-any%)\n"
    "  (define sysctl-name-regex %at-sb-any%)\n"
    "  (when (not (defined? 'iokit-registry-entry-class))\n"
    "    (define iokit-registry-entry-class iokit-user-client-class))\n"
    "  (when (not (defined? 'iokit-get-properties))\n"
    "    (define iokit-get-properties '%at-sb-noop-op%))\n"
    "  (when (not (defined? 'file-map-executable))\n"
    "    (define file-map-executable file-read-data))\n"
    "  (when (not (defined? 'file-test-existence))\n"
    "    (define file-test-existence file-read-metadata))\n"
    "  (when (not (defined? 'nvram-get))\n"
    "    (define nvram-get '%at-sb-noop-op%))\n"
    "  (when (not (defined? 'dynamic-code-generation))\n"
    "    (define dynamic-code-generation '%at-sb-noop-op%))\n"
    "  (define (%at-sb-filter-out% sym lst)\n"
    "    (cond ((null? lst) '())\n"
    "          ((eq? (car lst) sym) (%at-sb-filter-out% sym (cdr lst)))\n"
    "          (else (cons (car lst) (%at-sb-filter-out% sym (cdr lst))))))\n"
    "  (define (%at-sb-is-op? x)\n"
    "    (and (pair? x) (eq? (car x) 'operation)))\n"
    "  (define %at-orig-require-any% require-any)\n"
    "  (define (require-any . args)\n"
    "    (let ((cleaned (%at-sb-filter-out% '%at-sb-any% args)))\n"
    "      (if (null? cleaned) '%at-sb-any% (apply %at-orig-require-any% cleaned))))\n"
    "  (define %at-orig-require-all% require-all)\n"
    "  (define (require-all . args)\n"
    "    (let ((cleaned (%at-sb-filter-out% '%at-sb-any% args)))\n"
    "      (if (null? cleaned) '%at-sb-any% (apply %at-orig-require-all% cleaned))))\n"
    "  (define %at-orig-allow% allow)\n"
    "  (define (allow . args)\n"
    "    (let ((cleaned (%at-sb-filter-out% '%at-sb-any% (%at-sb-filter-out% '%at-sb-noop-op% args))))\n"
    "      (if (and (pair? cleaned) (%at-sb-is-op? (car cleaned)))\n"
    "          (apply %at-orig-allow% cleaned)\n"
    "          #t)))\n"
    "  (define %at-orig-deny% deny)\n"
    "  (define (deny . args)\n"
    "    (let ((cleaned (%at-sb-filter-out% '%at-sb-any% (%at-sb-filter-out% '%at-sb-noop-op% args))))\n"
    "      (if (and (pair? cleaned) (%at-sb-is-op? (car cleaned)))\n"
    "          (apply %at-orig-deny% cleaned)\n"
    "          #t))))\n";

static const char kATSeatbelt1010Suffix[] =
    "\n(allow file-read* (subpath \"/usr/local/lib/osx-on-osx10.9\"))\n";

static char *ATRewriteSeatbeltProfileFor109(const char *profile, uint64_t flags)
{
    if (profile == NULL || (flags & SANDBOX_NAMED) != 0) {
        return NULL;
    }
    const char *verEnd = strstr(profile, "(version 1)");
    if (verEnd == NULL) {
        return NULL;
    }
    verEnd += strlen("(version 1)");
    size_t prefixLen = (size_t)(verEnd - profile);
    size_t restLen = strlen(verEnd);
    size_t preambleLen = sizeof(kATSeatbelt1010Preamble) - 1;
    size_t suffixLen = sizeof(kATSeatbelt1010Suffix) - 1;
    char *rewritten = (char *)malloc(prefixLen + preambleLen + restLen + suffixLen + 1);
    if (rewritten == NULL) {
        return NULL;
    }
    memcpy(rewritten, profile, prefixLen);
    memcpy(rewritten + prefixLen, kATSeatbelt1010Preamble, preambleLen);
    memcpy(rewritten + prefixLen + preambleLen, verEnd, restLen);
    memcpy(rewritten + prefixLen + preambleLen + restLen, kATSeatbelt1010Suffix, suffixLen);
    rewritten[prefixLen + preambleLen + restLen + suffixLen] = '\0';
    return rewritten;
}

static int ATInterposedSandboxInitWithParameters(const char *profile,
                                                 uint64_t flags,
                                                 const char *const parameters[],
                                                 char **errorbuf)
{
    char *rewritten = ATRewriteSeatbeltProfileFor109(profile, flags);
    if (rewritten != NULL) {
        int rc = sandbox_init_with_parameters(rewritten, flags, parameters, errorbuf);
        free(rewritten);
        return rc;
    }
    return sandbox_init_with_parameters(profile, flags, parameters, errorbuf);
}

/* OS X 10.9 CoreText bug workaround:
 * CTFontManagerCreateFontDescriptorFromData() on 10.9 produces a descriptor
 * whose CTFontCreateWithFontDescriptor() crashes inside TFPFont::GetNumberOfGlyphs
 * / TCGFontCache::CopyFont when drawn (e.g. Chromium/Skia SpiderSymbol probe).
 * Backing the descriptor with a CGFontRef (via CGFontCreateWithDataProvider)
 * and realizing it through CTFontCreateWithGraphicsFont() fixes it cleanly
 * while preserving descriptor attribute propagation and CF lifetime management. */
static const CFStringRef kATOSXFillinsCGFontRefKey = CFSTR("ATOSXFillinsCGFontRef");

static CTFontDescriptorRef ATInterposedCTFontManagerCreateFontDescriptorFromData(CFDataRef data)
{
    if (data == NULL) {
        return NULL;
    }
    CGDataProviderRef provider = CGDataProviderCreateWithCFData(data);
    if (provider != NULL) {
        CGFontRef cgFont = CGFontCreateWithDataProvider(provider);
        CGDataProviderRelease(provider);
        if (cgFont != NULL) {
            CTFontRef tmpFont = CTFontCreateWithGraphicsFont(cgFont, 12.0, NULL, NULL);
            if (tmpFont != NULL) {
                CTFontDescriptorRef baseDesc = CTFontCopyFontDescriptor(tmpFont);
                CFRelease(tmpFont);
                if (baseDesc != NULL) {
                    const void *keys[1] = { kATOSXFillinsCGFontRefKey };
                    const void *vals[1] = { cgFont };
                    CFDictionaryRef extra = CFDictionaryCreate(kCFAllocatorDefault,
                                                               keys,
                                                               vals,
                                                               1,
                                                               &kCFTypeDictionaryKeyCallBacks,
                                                               &kCFTypeDictionaryValueCallBacks);
                    CTFontDescriptorRef result = NULL;
                    if (extra != NULL) {
                        result = CTFontDescriptorCreateCopyWithAttributes(baseDesc, extra);
                        CFRelease(extra);
                    }
                    CFRelease(baseDesc);
                    CGFontRelease(cgFont);
                    if (result != NULL) {
                        return result;
                    }
                }
            }
            CGFontRelease(cgFont);
        }
    }
    return CTFontManagerCreateFontDescriptorFromData(data);
}

static CTFontRef ATCreateFontFromAttachedCGFontIfPresent(CTFontDescriptorRef descriptor,
                                                         CGFloat size,
                                                         const CGAffineTransform *matrix)
{
    if (descriptor == NULL) {
        return NULL;
    }
    CFTypeRef val = CTFontDescriptorCopyAttribute(descriptor, kATOSXFillinsCGFontRefKey);
    if (val == NULL) {
        return NULL;
    }
    CTFontRef font = NULL;
    if (CFGetTypeID(val) == CGFontGetTypeID()) {
        CGFloat effSize = size;
        if (effSize <= 0.0) {
            CFTypeRef szAttr = CTFontDescriptorCopyAttribute(descriptor, kCTFontSizeAttribute);
            if (szAttr != NULL) {
                if (CFGetTypeID(szAttr) == CFNumberGetTypeID()) {
                    double d = 0.0;
                    if (CFNumberGetValue((CFNumberRef)szAttr, kCFNumberDoubleType, &d) && d > 0.0) {
                        effSize = (CGFloat)d;
                    }
                }
                CFRelease(szAttr);
            }
            if (effSize <= 0.0) {
                effSize = 12.0;
            }
        }
        font = CTFontCreateWithGraphicsFont((CGFontRef)val, effSize, matrix, NULL);
    }
    CFRelease(val);
    return font;
}

static CTFontRef ATInterposedCTFontCreateWithFontDescriptor(CTFontDescriptorRef descriptor,
                                                            CGFloat size,
                                                            const CGAffineTransform *matrix)
{
    CTFontRef font = ATCreateFontFromAttachedCGFontIfPresent(descriptor, size, matrix);
    if (font != NULL) {
        return font;
    }
    return CTFontCreateWithFontDescriptor(descriptor, size, matrix);
}

static CTFontRef ATInterposedCTFontCreateWithFontDescriptorAndOptions(CTFontDescriptorRef descriptor,
                                                                      CGFloat size,
                                                                      const CGAffineTransform *matrix,
                                                                      CTFontOptions options)
{
    CTFontRef font = ATCreateFontFromAttachedCGFontIfPresent(descriptor, size, matrix);
    if (font != NULL) {
        return font;
    }
    return CTFontCreateWithFontDescriptorAndOptions(descriptor, size, matrix, options);
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static int ATInterposedSandboxInit(const char *profile, uint64_t flags, char **errorbuf)
{
    char *rewritten = ATRewriteSeatbeltProfileFor109(profile, flags);
    if (rewritten != NULL) {
        int rc = sandbox_init(rewritten, flags, errorbuf);
        free(rewritten);
        return rc;
    }
    return sandbox_init(profile, flags, errorbuf);
}

static dispatch_queue_t ATInterposedDispatchGetGlobalQueue(long identifier, unsigned long flags)
{
    long mapped = identifier;
    switch (identifier) {
        case 0x21: /* QOS_CLASS_USER_INTERACTIVE */
        case 0x19: /* QOS_CLASS_USER_INITIATED */
            mapped = DISPATCH_QUEUE_PRIORITY_HIGH;
            break;
        case 0x15: /* QOS_CLASS_DEFAULT */
            mapped = DISPATCH_QUEUE_PRIORITY_DEFAULT;
            break;
        case 0x11: /* QOS_CLASS_UTILITY */
            mapped = DISPATCH_QUEUE_PRIORITY_LOW;
            break;
        case 0x09: /* QOS_CLASS_BACKGROUND */
            mapped = DISPATCH_QUEUE_PRIORITY_BACKGROUND;
            break;
        default:
            break;
    }
    dispatch_queue_t q = dispatch_get_global_queue(mapped, flags);
    if (q == NULL && identifier > DISPATCH_QUEUE_PRIORITY_HIGH) {
        q = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, flags);
    }
    return q;
}

__attribute__((used))
static struct {
    const void *replacement;
    const void *replacee;
} ATInfoDictInterposers[] __attribute__((section("__DATA,__interpose"))) = {
    { (const void *)ATInterposedCFBundleGetInfoDictionary,
      (const void *)CFBundleGetInfoDictionary },
    { (const void *)ATInterposedCFBundleGetValueForInfoDictionaryKey,
      (const void *)CFBundleGetValueForInfoDictionaryKey },
    { (const void *)ATInterposedSandboxInitWithParameters,
      (const void *)sandbox_init_with_parameters },
    { (const void *)ATInterposedSandboxInit,
      (const void *)sandbox_init },
    { (const void *)ATInterposedCTFontManagerCreateFontDescriptorFromData,
      (const void *)CTFontManagerCreateFontDescriptorFromData },
    { (const void *)ATInterposedCTFontCreateWithFontDescriptor,
      (const void *)CTFontCreateWithFontDescriptor },
    { (const void *)ATInterposedCTFontCreateWithFontDescriptorAndOptions,
      (const void *)CTFontCreateWithFontDescriptorAndOptions },
    { (const void *)ATInterposedDispatchGetGlobalQueue,
      (const void *)dispatch_get_global_queue },
};
#pragma clang diagnostic pop

#endif /* __APPLE__ */
