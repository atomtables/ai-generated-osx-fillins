#import <CoreFoundation/CoreFoundation.h>
#import <Foundation/Foundation.h>
#import <pthread.h>
#import <stdlib.h>
#import <string.h>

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

__attribute__((used))
static struct {
    const void *replacement;
    const void *replacee;
} ATInfoDictInterposers[] __attribute__((section("__DATA,__interpose"))) = {
    { (const void *)ATInterposedCFBundleGetInfoDictionary,
      (const void *)CFBundleGetInfoDictionary },
    { (const void *)ATInterposedCFBundleGetValueForInfoDictionaryKey,
      (const void *)CFBundleGetValueForInfoDictionaryKey },
};

#endif /* __APPLE__ */
