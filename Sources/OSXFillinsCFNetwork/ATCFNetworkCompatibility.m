#import <Foundation/Foundation.h>
#import <CoreFoundation/CoreFoundation.h>
#import <CFNetwork/CFNetwork.h>
#import <Security/Security.h>
#import <CommonCrypto/CommonDigest.h>
#import <objc/runtime.h>
#import <dlfcn.h>
#import <pthread.h>
#import <signal.h>
#import <sys/stat.h>
#import <unistd.h>
#import <errno.h>

#define AT_CFN_EXPORT __attribute__((visibility("default")))

#pragma mark - Opaque Private CFNetwork Types

typedef const struct _CFCachedURLResponse *CFCachedURLResponseRef;
typedef const struct _CFURLRequest        *CFURLRequestRef;
typedef struct _CFURLRequest              *CFMutableURLRequestRef;
typedef const struct _CFURLResponse       *CFURLResponseRef;
typedef struct _CFURLCache                *CFURLCacheRef;
typedef struct _CFURLConnection           *CFURLConnectionRef;
typedef struct _CFHTTPCookieStorage       *CFHTTPCookieStorageRef;
typedef struct _CFHTTPCookie              *CFHTTPCookieRef;
typedef const struct _CFURLStorageSession *CFURLStorageSessionRef;

typedef CFIndex CFURLCacheStoragePolicy;
typedef CFIndex CFHTTPCookieAcceptPolicy;

#pragma mark - Native 10.9 CFNetwork Dynamic Symbol Loader

static void *native_cfnetwork_handle(void) {
    static void *handle = NULL;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        const char *path = "/System/Library/Frameworks/CFNetwork.framework/Versions/A/CFNetwork";
        handle = dlopen(path, RTLD_LAZY | RTLD_NOLOAD);
        if (!handle) {
            handle = dlopen(path, RTLD_LAZY);
        }
    });
    return handle;
}

static void *native_cfn_sym(const char *name) {
    void *h = native_cfnetwork_handle();
    return h ? dlsym(h, name) : NULL;
}

#pragma mark - Safe Associated Object Helper for CFTypeRef

static pthread_mutex_t gSideTableLock = PTHREAD_MUTEX_INITIALIZER;
static CFMutableDictionaryRef gSideTable = NULL;

static void cfn_set_assoc(CFTypeRef obj, const void *key, CFTypeRef value) {
    if (!obj) return;
    if (object_getClass((id)obj) != Nil) {
        objc_setAssociatedObject((id)obj, key, (id)value, OBJC_ASSOCIATION_RETAIN);
        return;
    }
    pthread_mutex_lock(&gSideTableLock);
    if (!gSideTable) {
        gSideTable = CFDictionaryCreateMutable(kCFAllocatorDefault, 0, NULL, &kCFTypeDictionaryValueCallBacks);
    }
    CFMutableDictionaryRef perObj = (CFMutableDictionaryRef)CFDictionaryGetValue(gSideTable, obj);
    if (!perObj && value) {
        perObj = CFDictionaryCreateMutable(kCFAllocatorDefault, 0, NULL, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(gSideTable, obj, perObj);
        CFRelease(perObj);
    }
    if (perObj) {
        if (value) {
            CFDictionarySetValue(perObj, key, value);
        } else {
            CFDictionaryRemoveValue(perObj, key);
        }
    }
    pthread_mutex_unlock(&gSideTableLock);
}

static CFTypeRef cfn_get_assoc(CFTypeRef obj, const void *key) {
    if (!obj) return NULL;
    if (object_getClass((id)obj) != Nil) {
        return (CFTypeRef)objc_getAssociatedObject((id)obj, key);
    }
    CFTypeRef result = NULL;
    pthread_mutex_lock(&gSideTableLock);
    if (gSideTable) {
        CFMutableDictionaryRef perObj = (CFMutableDictionaryRef)CFDictionaryGetValue(gSideTable, obj);
        if (perObj) {
            result = CFDictionaryGetValue(perObj, key);
        }
    }
    pthread_mutex_unlock(&gSideTableLock);
    return result;
}

#pragma mark - 1. NSURLSession & Conditional Connection Constants (7)

AT_CFN_EXPORT const float NSURLSessionTaskPriorityLow     = 0.0f;
AT_CFN_EXPORT const float NSURLSessionTaskPriorityDefault = 0.5f;
AT_CFN_EXPORT const float NSURLSessionTaskPriorityHigh    = 1.0f;

AT_CFN_EXPORT const CFStringRef kNSURLSessionLaunchOnDemandClientIdentifierKey  = CFSTR("NSURLSessionLaunchOnDemandClientIdentifierKey");
AT_CFN_EXPORT const CFStringRef kNSURLSessionLaunchOnDemandNotificationName     = CFSTR("com.apple.nsurlsessiond.launchondemand");
AT_CFN_EXPORT const CFStringRef kNSURLSessionLaunchOnDemandSessionIdentifierKey = CFSTR("NSURLSessionLaunchOnDemandSessionIdentifierKey");
AT_CFN_EXPORT const CFStringRef kConditionalConnectionRequirementTimeWindowDelay = CFSTR("kConditionalConnectionRequirementTimeWindowDelay");

#pragma mark - 2. NSURLConnection Background Download Constants (6)

AT_CFN_EXPORT NSString *const NSURLConnectionBackgroundDownloadCompletedInvocation    = @"NSURLConnectionBackgroundDownloadCompletedInvocation";
AT_CFN_EXPORT NSString *const NSURLConnectionBackgroundDownloadDestinationURL         = @"NSURLConnectionBackgroundDownloadDestinationURL";
AT_CFN_EXPORT NSString *const NSURLConnectionBackgroundDownloadIdentifier             = @"NSURLConnectionBackgroundDownloadIdentifier";
AT_CFN_EXPORT NSString *const NSURLConnectionBackgroundDownloadMediaKind              = @"NSURLConnectionBackgroundDownloadMediaKind";
AT_CFN_EXPORT NSString *const NSURLConnectionBackgroundDownloadPreCompletedInvocation = @"NSURLConnectionBackgroundDownloadPreCompletedInvocation";
AT_CFN_EXPORT NSString *const NSURLConnectionIsBackgroundDownload                     = @"NSURLConnectionIsBackgroundDownload";

#pragma mark - 3. CFStream Property & Error Key Constants (25)

// Single-underscore C names (Mach-O __kCFStream...)
AT_CFN_EXPORT const CFStringRef _kCFStreamErrorCodeKey                             = CFSTR("_kCFStreamErrorCodeKey");
AT_CFN_EXPORT const CFStringRef _kCFStreamErrorDomainKey                           = CFSTR("_kCFStreamErrorDomainKey");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyAllowExpensiveAccess             = CFSTR("_kCFStreamPropertyAllowExpensiveAccess");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyConnectionIsExpensive            = CFSTR("_kCFStreamPropertyConnectionIsExpensive");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyConnectionPoolName               = CFSTR("_kCFStreamPropertyConnectionPoolName");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyConnectionPoolPriority           = CFSTR("_kCFStreamPropertyConnectionPoolPriority");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyConnectionViabilityChangedBlock  = CFSTR("_kCFStreamPropertyConnectionViabilityChangedBlock");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyDNSIncludeAWDL                   = CFSTR("_kCFStreamPropertyDNSIncludeAWDL");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyDNSIncludeP2P                    = CFSTR("_kCFStreamPropertyDNSIncludeP2P");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyHasBetterRoute                   = CFSTR("_kCFStreamPropertyHasBetterRoute");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyIndefiniteConnectionKickInterval = CFSTR("_kCFStreamPropertyIndefiniteConnectionKickInterval");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyLedBellyServiceIdentifier        = CFSTR("_kCFStreamPropertyLedBellyServiceIdentifier");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyQOSClass                         = CFSTR("_kCFStreamPropertyQOSClass");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertySocketPeerName                   = CFSTR("_kCFStreamPropertySocketPeerName");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyTCPAdaptiveReadTimeout           = CFSTR("_kCFStreamPropertyTCPAdaptiveReadTimeout");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyTCPAdaptiveWriteTimeout          = CFSTR("_kCFStreamPropertyTCPAdaptiveWriteTimeout");
AT_CFN_EXPORT const CFStringRef _kCFStreamPropertyWatchdogTimeout                  = CFSTR("_kCFStreamPropertyWatchdogTimeout");
AT_CFN_EXPORT const CFStringRef _kCFStreamSocketEnableECN                          = CFSTR("_kCFStreamSocketEnableECN");

// No-underscore C names (Mach-O _kCFStream...)
AT_CFN_EXPORT const CFStringRef kCFStreamPropertyConnectionIsLedbelly              = CFSTR("kCFStreamPropertyConnectionIsLedbelly");
AT_CFN_EXPORT const CFStringRef kCFStreamPropertyDUETConditional                   = CFSTR("kCFStreamPropertyDUETConditional");
AT_CFN_EXPORT const CFStringRef kCFStreamPropertyMPTCPConnectedSubflowCount        = CFSTR("kCFStreamPropertyMPTCPConnectedSubflowCount");
AT_CFN_EXPORT const CFStringRef kCFStreamPropertyMPTCPPrimarySubflowInterfaceName  = CFSTR("kCFStreamPropertyMPTCPPrimarySubflowInterfaceName");
AT_CFN_EXPORT const CFStringRef kCFStreamPropertyMPTCPSubflowCount                 = CFSTR("kCFStreamPropertyMPTCPSubflowCount");
AT_CFN_EXPORT const CFStringRef kCFStreamPropertyMPTCPSubflowSwitchCounts          = CFSTR("kCFStreamPropertyMPTCPSubflowSwitchCounts");
AT_CFN_EXPORT const CFStringRef kCFStreamPropertyPowerNap                          = CFSTR("kCFStreamPropertyPowerNap");

#pragma mark - 4. Core Utilities (dep_CFPropertyListWriteToStream, _CreateCanonicalURL, _ExtractCStringfromCFStringRef, cfnTranslateCFError)

AT_CFN_EXPORT CFIndex dep_CFPropertyListWriteToStream(CFPropertyListRef propertyList,
                                                   CFWriteStreamRef stream,
                                                   CFPropertyListFormat format,
                                                   CFStringRef *errorString) {
    if (!propertyList || !stream) {
        if (errorString) *errorString = CFRetain(CFSTR("Invalid property list or write stream"));
        return 0;
    }
    CFErrorRef err = NULL;
    CFIndex written = CFPropertyListWrite(propertyList, stream, format, 0, &err);
    if (written == 0 && err) {
        if (errorString) {
            *errorString = CFErrorCopyDescription(err);
        }
        CFRelease(err);
    } else if (errorString) {
        *errorString = NULL;
    }
    return written;
}

AT_CFN_EXPORT char *_ExtractCStringfromCFStringRef(CFStringRef str) {
    if (!str) return NULL;
    CFIndex len = CFStringGetLength(str);
    CFIndex maxSize = CFStringGetMaximumSizeForEncoding(len, kCFStringEncodingUTF8) + 1;
    char *buf = (char *)malloc((size_t)maxSize);
    if (!buf) return NULL;
    if (!CFStringGetCString(str, buf, maxSize, kCFStringEncodingUTF8)) {
        free(buf);
        return NULL;
    }
    return buf;
}

AT_CFN_EXPORT CFURLRef _CreateCanonicalURL(CFAllocatorRef allocator, CFURLRef url) {
    if (!url) return NULL;
    if (!allocator) allocator = kCFAllocatorDefault;
    
    @autoreleasepool {
        CFURLRef absURL = CFURLCopyAbsoluteURL(url);
        NSURL *nsURL = (NSURL *)(absURL ? absURL : CFRetain(url));
        NSURLComponents *comps = [NSURLComponents componentsWithURL:nsURL resolvingAgainstBaseURL:YES];
        if (!comps) {
            return (CFURLRef)nsURL; // already retained
        }
        
        if (comps.scheme.length > 0) {
            comps.scheme = [comps.scheme lowercaseString];
        }
        if (comps.host.length > 0) {
            comps.host = [comps.host lowercaseString];
        }
        
        // Strip default ports for standard schemes
        NSString *scheme = comps.scheme;
        NSNumber *port = comps.port;
        if (port) {
            NSInteger p = [port integerValue];
            if (([scheme isEqualToString:@"http"]  && p == 80)  ||
                ([scheme isEqualToString:@"https"] && p == 443) ||
                ([scheme isEqualToString:@"ftp"]   && p == 21)) {
                comps.port = nil;
            }
        }
        
        // Normalize path dot-segments and enforce "/" for empty http(s) paths
        NSString *path = comps.path;
        if (([scheme isEqualToString:@"http"] || [scheme isEqualToString:@"https"]) &&
            (path == nil || path.length == 0)) {
            comps.path = @"/";
        } else if (path.length > 0 && ([path rangeOfString:@"/."].location != NSNotFound)) {
            BOOL trailingSlash = [path hasSuffix:@"/"] || [path hasSuffix:@"/."] || [path hasSuffix:@"/.."];
            NSString *standardized = [path stringByStandardizingPath];
            if (trailingSlash && ![standardized hasSuffix:@"/"]) {
                standardized = [standardized stringByAppendingString:@"/"];
            }
            if (![standardized hasPrefix:@"/"]) {
                standardized = [@"/" stringByAppendingString:standardized];
            }
            comps.path = standardized;
        }
        
        NSURL *canonical = [comps URL];
        CFRelease(nsURL);
        if (!canonical) {
            return CFURLCopyAbsoluteURL(url);
        }
        if (allocator == kCFAllocatorDefault) {
            return (CFURLRef)[canonical retain];
        }
        CFStringRef str = (CFStringRef)[canonical absoluteString];
        return CFURLCreateWithString(allocator, str, NULL);
    }
}

AT_CFN_EXPORT NSError *cfnTranslateCFError(CFErrorRef cfError, CFURLRef url) {
    if (!cfError) return nil;
    
    @autoreleasepool {
        CFStringRef cfDomain = CFErrorGetDomain(cfError);
        CFIndex cfCode = CFErrorGetCode(cfError);
        CFDictionaryRef cfUserInfo = CFErrorCopyUserInfo(cfError);
        
        NSMutableDictionary *userInfo = cfUserInfo
        ? [NSMutableDictionary dictionaryWithDictionary:(NSDictionary *)cfUserInfo]
        : [NSMutableDictionary dictionary];
        if (cfUserInfo) CFRelease(cfUserInfo);
        
        if (url) {
            NSURL *nsURL = (NSURL *)url;
            if (!userInfo[NSURLErrorFailingURLErrorKey]) {
                userInfo[NSURLErrorFailingURLErrorKey] = nsURL;
            }
            if (!userInfo[NSURLErrorFailingURLStringErrorKey] && [nsURL absoluteString]) {
                userInfo[NSURLErrorFailingURLStringErrorKey] = [nsURL absoluteString];
            }
        }
        
        NSString *outDomain = (NSString *)cfDomain;
        NSInteger outCode = (NSInteger)cfCode;
        
        if (cfDomain && CFEqual(cfDomain, kCFErrorDomainCFNetwork)) {
            outDomain = NSURLErrorDomain;
            if (cfCode == kCFHostErrorHostNotFound || cfCode == kCFHostErrorUnknown) {
                outCode = NSURLErrorCannotFindHost;
            } else if (cfCode == kCFErrorHTTPAuthenticationTypeUnsupported ||
                       cfCode == kCFErrorHTTPBadCredentials) {
                outCode = NSURLErrorUserAuthenticationRequired;
            } else if (cfCode == kCFErrorHTTPConnectionLost) {
                outCode = NSURLErrorNetworkConnectionLost;
            } else if (cfCode == kCFErrorHTTPParseFailure) {
                outCode = NSURLErrorCannotParseResponse;
            } else if (cfCode == kCFErrorHTTPRedirectionLoopDetected) {
                outCode = NSURLErrorHTTPTooManyRedirects;
            } else if (cfCode == kCFErrorHTTPBadURL) {
                outCode = NSURLErrorBadURL;
            } else if (cfCode == kCFErrorHTTPProxyConnectionFailure ||
                       cfCode == kCFErrorHTTPSProxyConnectionFailure) {
                outCode = NSURLErrorCannotConnectToHost;
            }
            // kCFURLError* codes (-999 .. -3007) match NSURLError* numerically.
        } else if (cfDomain && CFEqual(cfDomain, kCFErrorDomainPOSIX)) {
            userInfo[NSUnderlyingErrorKey] = (NSError *)cfError;
            switch (cfCode) {
                case ECANCELED:    outDomain = NSURLErrorDomain; outCode = NSURLErrorCancelled; break;
                case ETIMEDOUT:    outDomain = NSURLErrorDomain; outCode = NSURLErrorTimedOut; break;
                case ECONNREFUSED: outDomain = NSURLErrorDomain; outCode = NSURLErrorCannotConnectToHost; break;
                case ECONNRESET:
                case EPIPE:        outDomain = NSURLErrorDomain; outCode = NSURLErrorNetworkConnectionLost; break;
                case ENETDOWN:
                case ENETUNREACH:
                case EHOSTUNREACH: outDomain = NSURLErrorDomain; outCode = NSURLErrorNotConnectedToInternet; break;
                default:           outDomain = NSPOSIXErrorDomain; break;
            }
        } else if (cfDomain && CFEqual(cfDomain, kCFErrorDomainOSStatus)) {
            userInfo[NSUnderlyingErrorKey] = (NSError *)cfError;
            if (cfCode <= -9800 && cfCode >= -9899) {
                // SecureTransport SSL errors
                outDomain = NSURLErrorDomain;
                switch (cfCode) {
                    case errSSLXCertChainInvalid:
                    case errSSLUnknownRootCert:   outCode = NSURLErrorServerCertificateUntrusted; break;
                    case errSSLCertExpired:
                    case errSSLCertNotYetValid:   outCode = NSURLErrorServerCertificateHasBadDate; break;
                    case errSSLHostNameMismatch:  outCode = NSURLErrorServerCertificateHasUnknownRoot; break;
                    case errSSLClientCertRequested: outCode = NSURLErrorClientCertificateRequired; break;
                    default:                      outCode = NSURLErrorSecureConnectionFailed; break;
                }
            } else {
                outDomain = NSOSStatusErrorDomain;
            }
        }
        
        NSError *translated = [[NSError alloc] initWithDomain:(outDomain ?: NSURLErrorDomain)
                                                         code:outCode
                                                     userInfo:userInfo];
        return [translated autorelease];
    }
}

#pragma mark - 5. CFHTTPCookieStorage Main-Document-URL SPIs (2)

typedef CFArrayRef (*fn_CFHTTPCookieStorageCopyCookiesForURL)(CFHTTPCookieStorageRef, CFURLRef, Boolean);
typedef CFHTTPCookieAcceptPolicy (*fn_CFHTTPCookieStorageGetCookieAcceptPolicy)(CFHTTPCookieStorageRef);
typedef CFHTTPCookieStorageRef (*fn_CFHTTPCookieStorageGetDefault)(CFAllocatorRef);
typedef CFStringRef (*fn_CFHTTPCookieGetDomain)(CFHTTPCookieRef);
typedef CFDictionaryRef (*fn_CFHTTPCookieCopyRequestHeaderFields)(CFAllocatorRef, CFArrayRef);

static BOOL host_matches_cookie_domain(NSString *host, NSString *domain) {
    if (!host.length || !domain.length) return NO;
    NSString *h = [host lowercaseString];
    NSString *d = [domain lowercaseString];
    if ([d hasPrefix:@"."]) {
        NSString *bare = [d substringFromIndex:1];
        return [h isEqualToString:bare] || [h hasSuffix:d];
    }
    return [h isEqualToString:d] || [h hasSuffix:[@"." stringByAppendingString:d]];
}

AT_CFN_EXPORT CFArrayRef _CFHTTPCookieStorageCopyCookiesForURLWithMainDocumentURL(
                                                                               CFHTTPCookieStorageRef inCookieStorage,
                                                                               CFURLRef inURL,
                                                                               CFURLRef inMainDocumentURL,
                                                                               Boolean sendSecureCookies)
{
    if (!inURL) return CFArrayCreate(kCFAllocatorDefault, NULL, 0, &kCFTypeArrayCallBacks);
    
    fn_CFHTTPCookieStorageGetDefault getDefault =
    (fn_CFHTTPCookieStorageGetDefault)native_cfn_sym("CFHTTPCookieStorageGetDefault");
    fn_CFHTTPCookieStorageCopyCookiesForURL copyCookies =
    (fn_CFHTTPCookieStorageCopyCookiesForURL)native_cfn_sym("CFHTTPCookieStorageCopyCookiesForURL");
    fn_CFHTTPCookieStorageGetCookieAcceptPolicy getPolicy =
    (fn_CFHTTPCookieStorageGetCookieAcceptPolicy)native_cfn_sym("CFHTTPCookieStorageGetCookieAcceptPolicy");
    fn_CFHTTPCookieGetDomain getDomain =
    (fn_CFHTTPCookieGetDomain)native_cfn_sym("CFHTTPCookieGetDomain");
    
    CFHTTPCookieStorageRef storage = inCookieStorage;
    if (!storage && getDefault) {
        storage = getDefault(kCFAllocatorDefault);
    }
    
    if (!storage || !copyCookies) {
        // Fallback via Foundation NSHTTPCookieStorage
        @autoreleasepool {
            NSHTTPCookieStorage *nsStorage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
            NSArray *cookies = [nsStorage cookiesForURL:(NSURL *)inURL];
            return (CFArrayRef)[(cookies ?: @[]) copy];
        }
    }
    
    CFHTTPCookieAcceptPolicy policy = getPolicy ? getPolicy(storage) : 0; // 0=Always, 1=Never, 2=OnlyFromMainDocumentDomain
    if (policy == 1) {
        return CFArrayCreate(kCFAllocatorDefault, NULL, 0, &kCFTypeArrayCallBacks);
    }
    
    CFArrayRef allCookies = copyCookies(storage, inURL, sendSecureCookies);
    if (!allCookies) {
        return CFArrayCreate(kCFAllocatorDefault, NULL, 0, &kCFTypeArrayCallBacks);
    }
    
    if (policy != 2 || !inMainDocumentURL || !getDomain) {
        return allCookies;
    }
    
    @autoreleasepool {
        NSString *mainHost = [(NSURL *)inMainDocumentURL host];
        if (!mainHost.length) {
            return allCookies;
        }
        CFIndex count = CFArrayGetCount(allCookies);
        CFMutableArrayRef filtered = CFArrayCreateMutable(kCFAllocatorDefault, count, &kCFTypeArrayCallBacks);
        for (CFIndex i = 0; i < count; i++) {
            CFHTTPCookieRef cookie = (CFHTTPCookieRef)CFArrayGetValueAtIndex(allCookies, i);
            CFStringRef domain = getDomain(cookie);
            if (domain && host_matches_cookie_domain(mainHost, (NSString *)domain)) {
                CFArrayAppendValue(filtered, cookie);
            }
        }
        CFRelease(allCookies);
        return filtered;
    }
}

AT_CFN_EXPORT CFDictionaryRef _CFHTTPCookieStorageCopyRequestHeaderFieldsForURLWithMainDocumentURL(
                                                                                                CFHTTPCookieStorageRef inCookieStorage,
                                                                                                CFURLRef inURL,
                                                                                                CFURLRef inMainDocumentURL)
{
    if (!inURL) return CFDictionaryCreate(kCFAllocatorDefault, NULL, NULL, 0,
                                          &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    
    Boolean sendSecure = false;
    CFStringRef scheme = CFURLCopyScheme(inURL);
    if (scheme) {
        sendSecure = (CFStringCompare(scheme, CFSTR("https"), kCFCompareCaseInsensitive) == kCFCompareEqualTo ||
                      CFStringCompare(scheme, CFSTR("wss"),   kCFCompareCaseInsensitive) == kCFCompareEqualTo);
        CFRelease(scheme);
    }
    
    CFArrayRef cookies = _CFHTTPCookieStorageCopyCookiesForURLWithMainDocumentURL(
                                                                                  inCookieStorage, inURL, inMainDocumentURL, sendSecure);
    if (!cookies) {
        return CFDictionaryCreate(kCFAllocatorDefault, NULL, NULL, 0,
                                  &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    }
    
    fn_CFHTTPCookieCopyRequestHeaderFields copyHeaders =
    (fn_CFHTTPCookieCopyRequestHeaderFields)native_cfn_sym("CFHTTPCookieCopyRequestHeaderFields");
    CFDictionaryRef headers = NULL;
    if (copyHeaders) {
        headers = copyHeaders(kCFAllocatorDefault, cookies);
    } else {
        @autoreleasepool {
            NSDictionary *dict = [NSHTTPCookie requestHeaderFieldsWithCookies:(NSArray *)cookies];
            headers = (CFDictionaryRef)[(dict ?: @{}) copy];
        }
    }
    CFRelease(cookies);
    return headers ?: CFDictionaryCreate(kCFAllocatorDefault, NULL, NULL, 0,
                                         &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
}

#pragma mark - 6. CFCachedURLResponse SPIs (10)

typedef CFDataRef (*fn_CFCachedURLResponseGetReceiverData)(CFCachedURLResponseRef);
typedef CFDictionaryRef (*fn_CFCachedURLResponseGetUserInfo)(CFCachedURLResponseRef);
typedef CFURLCacheStoragePolicy (*fn_CFCachedURLResponseGetStoragePolicy)(CFCachedURLResponseRef);
typedef CFURLResponseRef (*fn_CFCachedURLResponseGetWrappedResponse)(CFCachedURLResponseRef);
typedef CFCachedURLResponseRef (*fn_CFCachedURLResponseCreateWithUserInfo)(
                                                                           CFAllocatorRef, CFURLResponseRef, CFDataRef, CFDictionaryRef, CFURLCacheStoragePolicy);
typedef CFURLRequestRef (*fn_CFURLRequestCreateCopy)(CFAllocatorRef, CFURLRequestRef);
typedef CFURLRef (*fn_CFURLRequestGetURL)(CFURLRequestRef);
typedef CFURLRef (*fn_CFURLResponseGetURL)(CFURLResponseRef);

static const char kAssocWrappedRequestKey = 0;
static const char kAssocEncodedUserInfoKey = 0;
static const char kAssocHashedKey = 0;

AT_CFN_EXPORT CFDataRef CFCachedURLResponseCopyReceiverData(CFCachedURLResponseRef cachedResponse) {
    if (!cachedResponse) return NULL;
    fn_CFCachedURLResponseGetReceiverData getData =
    (fn_CFCachedURLResponseGetReceiverData)native_cfn_sym("CFCachedURLResponseGetReceiverData");
    if (getData) {
        CFDataRef data = getData(cachedResponse);
        return data ? (CFDataRef)CFRetain(data) : NULL;
    }
    if ([(id)cachedResponse isKindOfClass:[NSCachedURLResponse class]]) {
        NSData *d = [(NSCachedURLResponse *)cachedResponse data];
        return d ? (CFDataRef)[d retain] : NULL;
    }
    return NULL;
}

AT_CFN_EXPORT CFIndex _CFCachedURLResponseGetEncodedReceiverDataLength(CFCachedURLResponseRef cachedResponse) {
    CFDataRef data = CFCachedURLResponseCopyReceiverData(cachedResponse);
    if (!data) return 0;
    CFIndex len = CFDataGetLength(data);
    CFRelease(data);
    return len;
}

AT_CFN_EXPORT CFIndex _CFCachedURLResponseGetSizeOfData(CFCachedURLResponseRef cachedResponse) {
    return _CFCachedURLResponseGetEncodedReceiverDataLength(cachedResponse);
}

AT_CFN_EXPORT CFURLCacheStoragePolicy _CFCachedURLResponseStoragePolicy(CFCachedURLResponseRef cachedResponse) {
    if (!cachedResponse) return 2; // NotAllowed
    fn_CFCachedURLResponseGetStoragePolicy getPolicy =
    (fn_CFCachedURLResponseGetStoragePolicy)native_cfn_sym("CFCachedURLResponseGetStoragePolicy");
    if (getPolicy) {
        return getPolicy(cachedResponse);
    }
    if ([(id)cachedResponse isKindOfClass:[NSCachedURLResponse class]]) {
        return (CFURLCacheStoragePolicy)[(NSCachedURLResponse *)cachedResponse storagePolicy];
    }
    return 0;
}

AT_CFN_EXPORT void _CFCachedURLResponseSetWrappedRequest(CFCachedURLResponseRef cachedResponse,
                                                      CFURLRequestRef request) {
    if (!cachedResponse) return;
    if (!request) {
        cfn_set_assoc(cachedResponse, &kAssocWrappedRequestKey, NULL);
        return;
    }
    fn_CFURLRequestCreateCopy copyReq =
    (fn_CFURLRequestCreateCopy)native_cfn_sym("CFURLRequestCreateCopy");
    CFURLRequestRef stored = copyReq ? copyReq(kCFAllocatorDefault, request) : (CFURLRequestRef)CFRetain(request);
    cfn_set_assoc(cachedResponse, &kAssocWrappedRequestKey, stored);
    if (stored) CFRelease(stored);
}

AT_CFN_EXPORT CFURLRequestRef CFCachedURLResponseCopyWrappedRequest(CFCachedURLResponseRef cachedResponse) {
    if (!cachedResponse) return NULL;
    CFURLRequestRef req = (CFURLRequestRef)cfn_get_assoc(cachedResponse, &kAssocWrappedRequestKey);
    return req ? (CFURLRequestRef)CFRetain(req) : NULL;
}

static CFDataRef cfn_encoded_userinfo_data(CFCachedURLResponseRef cachedResponse) {
    if (!cachedResponse) return NULL;
    CFDataRef cached = (CFDataRef)cfn_get_assoc(cachedResponse, &kAssocEncodedUserInfoKey);
    if (cached) return cached;
    
    CFDictionaryRef userInfo = NULL;
    fn_CFCachedURLResponseGetUserInfo getUserInfo =
    (fn_CFCachedURLResponseGetUserInfo)native_cfn_sym("CFCachedURLResponseGetUserInfo");
    if (getUserInfo) {
        userInfo = getUserInfo(cachedResponse);
    } else if ([(id)cachedResponse isKindOfClass:[NSCachedURLResponse class]]) {
        userInfo = (CFDictionaryRef)[(NSCachedURLResponse *)cachedResponse userInfo];
    }
    if (!userInfo) return NULL;
    
    CFDataRef encoded = CFPropertyListCreateData(
                                                 kCFAllocatorDefault, userInfo, kCFPropertyListBinaryFormat_v1_0, 0, NULL);
    if (!encoded) return NULL;
    
    cfn_set_assoc(cachedResponse, &kAssocEncodedUserInfoKey, encoded);
    CFRelease(encoded); // retained by association
    return (CFDataRef)cfn_get_assoc(cachedResponse, &kAssocEncodedUserInfoKey);
}

AT_CFN_EXPORT const UInt8 *_CFCachedURLGetEncodedUserInfoPtr(CFCachedURLResponseRef cachedResponse) {
    CFDataRef encoded = cfn_encoded_userinfo_data(cachedResponse);
    return encoded ? CFDataGetBytePtr(encoded) : NULL;
}

AT_CFN_EXPORT CFIndex _CFCachedURLResponseGetEncodedUserInfoLength(CFCachedURLResponseRef cachedResponse) {
    CFDataRef encoded = cfn_encoded_userinfo_data(cachedResponse);
    return encoded ? CFDataGetLength(encoded) : 0;
}

static CFStringRef cfn_sha1_hex_for_string(CFStringRef input) {
    if (!input) return NULL;
    char *utf8 = _ExtractCStringfromCFStringRef(input);
    if (!utf8) return NULL;
    unsigned char digest[CC_SHA1_DIGEST_LENGTH];
    CC_SHA1(utf8, (CC_LONG)strlen(utf8), digest);
    free(utf8);
    
    char hex[CC_SHA1_DIGEST_LENGTH * 2 + 1];
    static const char digits[] = "0123456789abcdef";
    for (int i = 0; i < CC_SHA1_DIGEST_LENGTH; i++) {
        hex[i * 2]     = digits[(digest[i] >> 4) & 0xF];
        hex[i * 2 + 1] = digits[digest[i] & 0xF];
    }
    hex[CC_SHA1_DIGEST_LENGTH * 2] = '\0';
    return CFStringCreateWithCString(kCFAllocatorDefault, hex, kCFStringEncodingASCII);
}

AT_CFN_EXPORT CFStringRef _CFCachedURLResponseGetHashedKey(CFCachedURLResponseRef cachedResponse) {
    if (!cachedResponse) return NULL;
    CFStringRef existing = (CFStringRef)cfn_get_assoc(cachedResponse, &kAssocHashedKey);
    if (existing) return existing;
    
    CFURLRef url = NULL;
    CFURLRequestRef req = CFCachedURLResponseCopyWrappedRequest(cachedResponse);
    if (req) {
        fn_CFURLRequestGetURL reqGetURL = (fn_CFURLRequestGetURL)native_cfn_sym("CFURLRequestGetURL");
        if (reqGetURL) url = reqGetURL(req);
    }
    if (!url) {
        fn_CFCachedURLResponseGetWrappedResponse getResp =
        (fn_CFCachedURLResponseGetWrappedResponse)native_cfn_sym("CFCachedURLResponseGetWrappedResponse");
        fn_CFURLResponseGetURL respGetURL =
        (fn_CFURLResponseGetURL)native_cfn_sym("CFURLResponseGetURL");
        if (getResp && respGetURL) {
            CFURLResponseRef resp = getResp(cachedResponse);
            if (resp) url = respGetURL(resp);
        }
    }
    
    CFStringRef key = NULL;
    if (url) {
        CFURLRef canon = _CreateCanonicalURL(kCFAllocatorDefault, url);
        if (canon) {
            key = cfn_sha1_hex_for_string(CFURLGetString(canon));
            CFRelease(canon);
        }
    }
    if (req) CFRelease(req);
    
    if (!key) {
        key = CFStringCreateWithFormat(kCFAllocatorDefault, NULL, CFSTR("%016lx"), (unsigned long)CFHash(cachedResponse));
    }
    cfn_set_assoc(cachedResponse, &kAssocHashedKey, key);
    CFRelease(key);
    return (CFStringRef)cfn_get_assoc(cachedResponse, &kAssocHashedKey);
}

AT_CFN_EXPORT CFCachedURLResponseRef __createCachedResponseFromParts(
                                                                  CFAllocatorRef allocator,
                                                                  CFURLResponseRef response,
                                                                  CFDataRef data,
                                                                  CFDictionaryRef userInfo,
                                                                  CFURLCacheStoragePolicy storagePolicy)
{
    if (!response) return NULL;
    if (!allocator) allocator = kCFAllocatorDefault;
    
    fn_CFCachedURLResponseCreateWithUserInfo createWithUI =
    (fn_CFCachedURLResponseCreateWithUserInfo)native_cfn_sym("CFCachedURLResponseCreateWithUserInfo");
    if (createWithUI) {
        return createWithUI(allocator, response, data, userInfo, storagePolicy);
    }
    
    // Fallback to Foundation NSCachedURLResponse
    @autoreleasepool {
        NSCachedURLResponse *cached = [[NSCachedURLResponse alloc]
                                       initWithResponse:(NSURLResponse *)response
                                       data:(NSData *)data
                                       userInfo:(NSDictionary *)userInfo
                                       storagePolicy:(NSURLCacheStoragePolicy)storagePolicy];
        return (CFCachedURLResponseRef)cached; // caller owns (+1)
    }
}

#pragma mark - 7. CFURLCacheFS File-System Blob Store SPIs (7)

typedef CFURLCacheRef (*fn_CFURLCacheCreate)(CFAllocatorRef, CFIndex, CFIndex, CFStringRef);
typedef void (*fn_CFURLCacheRemoveAllCachedResponses)(CFURLCacheRef);

static const char kAssocCacheFSPathKey = 0;

static NSString *cfn_fs_dir_from_obj(CFTypeRef cacheOrPath) {
    if (!cacheOrPath) return nil;
    if (CFGetTypeID(cacheOrPath) == CFStringGetTypeID()) {
        NSString *p = (NSString *)cacheOrPath;
        return [p hasSuffix:@"fsCachedData"] ? p : [p stringByAppendingPathComponent:@"fsCachedData"];
    }
    CFStringRef assoc = (CFStringRef)cfn_get_assoc(cacheOrPath, &kAssocCacheFSPathKey);
    if (assoc) return (NSString *)assoc;
    
    NSString *caches = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject];
    NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier] ?: @"com.apple.CFNetwork";
    return [[caches stringByAppendingPathComponent:bundleID] stringByAppendingPathComponent:@"fsCachedData"];
}

static CFURLCacheRef cfn_create_cache_fs_common(CFAllocatorRef allocator,
                                                CFIndex memoryCapacity,
                                                CFIndex diskCapacity,
                                                CFStringRef path)
{
    if (!allocator) allocator = kCFAllocatorDefault;
    fn_CFURLCacheCreate createCache = (fn_CFURLCacheCreate)native_cfn_sym("CFURLCacheCreate");
    CFURLCacheRef cache = createCache ? createCache(allocator, memoryCapacity, diskCapacity, path) : NULL;
    
    @autoreleasepool {
        NSString *basePath = path ? (NSString *)path : nil;
        if (!basePath.length) {
            NSString *caches = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject];
            NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier] ?: @"com.apple.CFNetwork";
            basePath = [caches stringByAppendingPathComponent:bundleID];
        }
        NSString *fsDir = [basePath stringByAppendingPathComponent:@"fsCachedData"];
        [[NSFileManager defaultManager] createDirectoryAtPath:fsDir
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:NULL];
        if (cache) {
            cfn_set_assoc(cache, &kAssocCacheFSPathKey, (CFStringRef)fsDir);
        }
    }
    return cache;
}

AT_CFN_EXPORT CFURLCacheRef _CFURLCacheCreateFS2(CFAllocatorRef allocator,
                                              CFIndex memoryCapacity,
                                              CFIndex diskCapacity,
                                              CFStringRef path) {
    return cfn_create_cache_fs_common(allocator, memoryCapacity, diskCapacity, path);
}

AT_CFN_EXPORT CFURLCacheRef _CFURLCacheCreateFS3(CFAllocatorRef allocator,
                                              CFIndex memoryCapacity,
                                              CFIndex diskCapacity,
                                              CFStringRef path,
                                              CFDictionaryRef options) {
    (void)options;
    return cfn_create_cache_fs_common(allocator, memoryCapacity, diskCapacity, path);
}

AT_CFN_EXPORT uint64_t _CFURLCacheFSGetFileSystemUsage(CFTypeRef cacheOrPath) {
    @autoreleasepool {
        NSString *fsDir = cfn_fs_dir_from_obj(cacheOrPath);
        if (!fsDir.length) return 0;
        
        uint64_t totalBytes = 0;
        NSFileManager *fm = [NSFileManager defaultManager];
        NSDirectoryEnumerator *enumerator = [fm enumeratorAtPath:fsDir];
        NSString *relPath = nil;
        while ((relPath = [enumerator nextObject]) != nil) {
            NSString *fullPath = [fsDir stringByAppendingPathComponent:relPath];
            struct stat st;
            if (lstat([fullPath fileSystemRepresentation], &st) == 0 && S_ISREG(st.st_mode)) {
                totalBytes += (uint64_t)st.st_size;
            }
        }
        return totalBytes;
    }
}

AT_CFN_EXPORT Boolean _CFURLCacheFSWriteCachedResponseToFS(CFTypeRef cacheOrPath,
                                                        CFCachedURLResponseRef cachedResponse,
                                                        CFStringRef key)
{
    if (!cachedResponse) return false;
    @autoreleasepool {
        NSString *fsDir = cfn_fs_dir_from_obj(cacheOrPath);
        if (!fsDir.length) return false;
        
        NSFileManager *fm = [NSFileManager defaultManager];
        [fm createDirectoryAtPath:fsDir withIntermediateDirectories:YES attributes:nil error:NULL];
        
        CFStringRef resolvedKey = key ? key : _CFCachedURLResponseGetHashedKey(cachedResponse);
        if (!resolvedKey) return false;
        
        NSString *safeName = [(NSString *)resolvedKey lastPathComponent];
        if (!safeName.length) return false;
        
        CFDataRef data = CFCachedURLResponseCopyReceiverData(cachedResponse);
        if (!data) return false;
        
        NSString *dest = [fsDir stringByAppendingPathComponent:safeName];
        BOOL ok = [(NSData *)data writeToFile:dest atomically:YES];
        CFRelease(data);
        return ok ? true : false;
    }
}

AT_CFN_EXPORT Boolean _CFURLCacheFSPurgeItemFromFileSystemStoreForKey(CFTypeRef cacheOrPath,
                                                                   CFStringRef key)
{
    if (!key) return false;
    @autoreleasepool {
        NSString *fsDir = cfn_fs_dir_from_obj(cacheOrPath);
        if (!fsDir.length) return false;
        NSString *safeName = [(NSString *)key lastPathComponent];
        if (!safeName.length) return false;
        NSString *target = [fsDir stringByAppendingPathComponent:safeName];
        return (unlink([target fileSystemRepresentation]) == 0) ? true : false;
    }
}

AT_CFN_EXPORT Boolean _CFURLCacheFSPurgeItemFromFileSystemStore(CFTypeRef cacheOrPath,
                                                             CFStringRef itemOrKey)
{
    if (!itemOrKey) return false;
    // Accept either an absolute file path or a bare filename key
    @autoreleasepool {
        NSString *str = (NSString *)itemOrKey;
        if ([str isAbsolutePath]) {
            return (unlink([str fileSystemRepresentation]) == 0) ? true : false;
        }
        return _CFURLCacheFSPurgeItemFromFileSystemStoreForKey(cacheOrPath, itemOrKey);
    }
}

AT_CFN_EXPORT void _CFURLCacheFSPurgeEntireFileSystemStore(CFTypeRef cacheOrPath) {
    @autoreleasepool {
        NSString *fsDir = cfn_fs_dir_from_obj(cacheOrPath);
        if (fsDir.length) {
            NSFileManager *fm = [NSFileManager defaultManager];
            NSArray *items = [fm contentsOfDirectoryAtPath:fsDir error:NULL];
            for (NSString *item in items) {
                [fm removeItemAtPath:[fsDir stringByAppendingPathComponent:item] error:NULL];
            }
        }
        if (cacheOrPath && CFGetTypeID(cacheOrPath) != CFStringGetTypeID()) {
            fn_CFURLCacheRemoveAllCachedResponses removeAll =
            (fn_CFURLCacheRemoveAllCachedResponses)native_cfn_sym("CFURLCacheRemoveAllCachedResponses");
            if (removeAll) {
                removeAll((CFURLCacheRef)cacheOrPath);
            }
        }
    }
}

#pragma mark - 8. HSTS, Request Protocol Filter, Timing Data & Plist Shims (5)

typedef void (*fn_CFNetworkResetHSTS)(void);
typedef void (*fn_CFURLRequestSetProtocolProperty)(CFMutableURLRequestRef, CFStringRef, CFTypeRef);
typedef CFStringRef (*fn_CFURLRequestCopyHTTPRequestMethod)(CFURLRequestRef);
typedef CFDictionaryRef (*fn_CFURLRequestCopyAllHTTPHeaderFields)(CFURLRequestRef);
typedef CFDataRef (*fn_CFURLRequestCopyHTTPRequestBody)(CFURLRequestRef);
typedef CFTimeInterval (*fn_CFURLRequestGetTimeoutInterval)(CFURLRequestRef);
typedef CFIndex (*fn_CFURLRequestGetCachePolicy)(CFURLRequestRef);
typedef CFURLRef (*fn_CFURLRequestGetMainDocumentURL)(CFURLRequestRef);
typedef Boolean (*fn_CFURLRequestShouldHandleHTTPCookies)(CFURLRequestRef);
typedef CFPropertyListRef (*fn_CFURLRequestCopyPropertyList)(CFAllocatorRef, CFURLRequestRef);

typedef CFStringRef (*fn_CFURLResponseGetMIMEType)(CFURLResponseRef);
typedef SInt64 (*fn_CFURLResponseGetExpectedContentLength)(CFURLResponseRef);
typedef CFStringRef (*fn_CFURLResponseGetTextEncodingName)(CFURLResponseRef);
typedef CFHTTPMessageRef (*fn_CFURLResponseGetHTTPResponse)(CFURLResponseRef);
typedef CFPropertyListRef (*fn_CFURLResponseCopyPropertyList)(CFAllocatorRef, CFURLResponseRef);

AT_CFN_EXPORT void _CFNetworkResetHSTSHostsSinceDate(CFURLStorageSessionRef session, CFDateRef sinceDate) {
    (void)session;
    @autoreleasepool {
        // 1. Prune ~/Library/Cookies/HSTS.plist on disk
        NSString *libDir = [NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask, YES) firstObject];
        NSString *hstsPath = [[libDir stringByAppendingPathComponent:@"Cookies"] stringByAppendingPathComponent:@"HSTS.plist"];
        NSMutableDictionary *plist = [NSMutableDictionary dictionaryWithContentsOfFile:hstsPath];
        if ([plist isKindOfClass:[NSMutableDictionary class]]) {
            NSDate *cutoff = (NSDate *)sinceDate;
            BOOL modified = NO;
            for (NSString *sessionKey in [[plist allKeys] copy]) {
                id section = plist[sessionKey];
                if (![section isKindOfClass:[NSDictionary class]]) continue;
                NSMutableDictionary *mutSection = [section mutableCopy];
                for (NSString *hostKey in [section allKeys]) {
                    NSDictionary *entry = section[hostKey];
                    if (!cutoff) {
                        [mutSection removeObjectForKey:hostKey];
                        modified = YES;
                    } else if ([entry isKindOfClass:[NSDictionary class]]) {
                        NSDate *ts = entry[@"Timestamp"] ?: entry[@"Date"];
                        if (!ts || [ts compare:cutoff] != NSOrderedAscending) {
                            [mutSection removeObjectForKey:hostKey];
                            modified = YES;
                        }
                    }
                }
                plist[sessionKey] = mutSection;
                [mutSection release];
            }
            if (modified) {
                [plist writeToFile:hstsPath atomically:YES];
            }
        }
        
        // 2. If resetting everything and native 10.9 exports _CFNetworkResetHSTS, flush in-memory cache too
        if (!sinceDate) {
            fn_CFNetworkResetHSTS resetAll = (fn_CFNetworkResetHSTS)native_cfn_sym("_CFNetworkResetHSTS");
            if (resetAll) resetAll();
        }
    }
}

AT_CFN_EXPORT void _CFURLRequestSetAllowedProtocolTypes(CFMutableURLRequestRef request, uint64_t protocolTypes) {
    if (!request) return;
    CFNumberRef num = CFNumberCreate(kCFAllocatorDefault, kCFNumberSInt64Type, &protocolTypes);
    if (!num) return;
    
    fn_CFURLRequestSetProtocolProperty setProp =
    (fn_CFURLRequestSetProtocolProperty)native_cfn_sym("CFURLRequestSetProtocolProperty");
    if (setProp) {
        setProp(request, CFSTR("_CFURLRequestAllowedProtocolTypes"), num);
    } else {
        cfn_set_assoc(request, (const void *)_CFURLRequestSetAllowedProtocolTypes, num);
    }
    CFRelease(num);
}

AT_CFN_EXPORT CFDictionaryRef _CFURLConnectionCopyTimingData(CFURLConnectionRef conn) {
    typedef CFDictionaryRef (*fn_CopyTiming)(CFURLConnectionRef);
    fn_CopyTiming nativeTiming = (fn_CopyTiming)native_cfn_sym("_CFURLConnectionCopyTimingData");
    if (nativeTiming) {
        return nativeTiming(conn);
    }
    
    @autoreleasepool {
        // Return a populated timing dictionary with standard CFNetwork timing keys
        // so callers inspecting numeric timing entries do not crash on NULL.
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        NSNumber *ts = @(now);
        NSDictionary *timing = @{
                                 @"_kCFNTimingDataFetchStart"            : ts,
                                 @"_kCFNTimingDataDomainLookupStart"     : ts,
                                 @"_kCFNTimingDataDomainLookupEnd"       : ts,
                                 @"_kCFNTimingDataConnectStart"          : ts,
                                 @"_kCFNTimingDataConnectEnd"            : ts,
                                 @"_kCFNTimingDataRequestStart"          : ts,
                                 @"_kCFNTimingDataRequestEnd"            : ts,
                                 @"_kCFNTimingDataResponseStart"         : ts,
                                 @"_kCFNTimingDataResponseEnd"           : ts,
                                 @"_kCFNTimingDataConnectionReused"      : @NO,
                                 @"_kCFNTimingDataProxyConnection"       : @NO,
                                 };
        return (CFDictionaryRef)[timing copy];
    }
}

AT_CFN_EXPORT CFPropertyListRef shim_CFURLRequestCopyPropertyList(CFAllocatorRef allocator, CFURLRequestRef request) {
    if (!request) return NULL;
    if (!allocator) allocator = kCFAllocatorDefault;
    
    fn_CFURLRequestCopyPropertyList nativeCopy =
    (fn_CFURLRequestCopyPropertyList)native_cfn_sym("CFURLRequestCopyPropertyList");
    if (nativeCopy) {
        return nativeCopy(allocator, request);
    }
    
    @autoreleasepool {
        NSMutableDictionary *plist = [NSMutableDictionary dictionary];
        fn_CFURLRequestGetURL getURL = (fn_CFURLRequestGetURL)native_cfn_sym("CFURLRequestGetURL");
        fn_CFURLRequestCopyHTTPRequestMethod copyMethod = (fn_CFURLRequestCopyHTTPRequestMethod)native_cfn_sym("CFURLRequestCopyHTTPRequestMethod");
        fn_CFURLRequestCopyAllHTTPHeaderFields copyHeaders = (fn_CFURLRequestCopyAllHTTPHeaderFields)native_cfn_sym("CFURLRequestCopyAllHTTPHeaderFields");
        fn_CFURLRequestCopyHTTPRequestBody copyBody = (fn_CFURLRequestCopyHTTPRequestBody)native_cfn_sym("CFURLRequestCopyHTTPRequestBody");
        fn_CFURLRequestGetTimeoutInterval getTimeout = (fn_CFURLRequestGetTimeoutInterval)native_cfn_sym("CFURLRequestGetTimeoutInterval");
        fn_CFURLRequestGetCachePolicy getPolicy = (fn_CFURLRequestGetCachePolicy)native_cfn_sym("CFURLRequestGetCachePolicy");
        fn_CFURLRequestGetMainDocumentURL getMainDoc = (fn_CFURLRequestGetMainDocumentURL)native_cfn_sym("CFURLRequestGetMainDocumentURL");
        fn_CFURLRequestShouldHandleHTTPCookies getCookies = (fn_CFURLRequestShouldHandleHTTPCookies)native_cfn_sym("CFURLRequestShouldHandleHTTPCookies");
        
        if (getURL) {
            CFURLRef u = getURL(request);
            if (u) plist[@"URL"] = [(NSURL *)u absoluteString] ?: @"";
        }
        if (copyMethod) {
            CFStringRef m = copyMethod(request);
            if (m) { plist[@"HTTPMethod"] = (NSString *)m; CFRelease(m); }
        }
        if (copyHeaders) {
            CFDictionaryRef h = copyHeaders(request);
            if (h) { plist[@"HTTPHeaderFields"] = (NSDictionary *)h; CFRelease(h); }
        }
        if (copyBody) {
            CFDataRef b = copyBody(request);
            if (b) { plist[@"HTTPBody"] = (NSData *)b; CFRelease(b); }
        }
        if (getTimeout) plist[@"TimeoutInterval"] = @(getTimeout(request));
        if (getPolicy)  plist[@"CachePolicy"]     = @(getPolicy(request));
        if (getMainDoc) {
            CFURLRef m = getMainDoc(request);
            if (m) plist[@"MainDocumentURL"] = [(NSURL *)m absoluteString] ?: @"";
        }
        if (getCookies) plist[@"ShouldHandleCookies"] = @(getCookies(request) ? YES : NO);
        
        return (CFPropertyListRef)[plist copy];
    }
}

AT_CFN_EXPORT CFPropertyListRef shim_CFURLResponseCopyPropertyList(CFAllocatorRef allocator, CFURLResponseRef response) {
    if (!response) return NULL;
    if (!allocator) allocator = kCFAllocatorDefault;
    
    fn_CFURLResponseCopyPropertyList nativeCopy =
    (fn_CFURLResponseCopyPropertyList)native_cfn_sym("CFURLResponseCopyPropertyList");
    if (nativeCopy) {
        return nativeCopy(allocator, response);
    }
    
    @autoreleasepool {
        NSMutableDictionary *plist = [NSMutableDictionary dictionary];
        fn_CFURLResponseGetURL getURL = (fn_CFURLResponseGetURL)native_cfn_sym("CFURLResponseGetURL");
        fn_CFURLResponseGetMIMEType getMIME = (fn_CFURLResponseGetMIMEType)native_cfn_sym("CFURLResponseGetMIMEType");
        fn_CFURLResponseGetExpectedContentLength getLen = (fn_CFURLResponseGetExpectedContentLength)native_cfn_sym("CFURLResponseGetExpectedContentLength");
        fn_CFURLResponseGetTextEncodingName getEnc = (fn_CFURLResponseGetTextEncodingName)native_cfn_sym("CFURLResponseGetTextEncodingName");
        fn_CFURLResponseGetHTTPResponse getHTTP = (fn_CFURLResponseGetHTTPResponse)native_cfn_sym("CFURLResponseGetHTTPResponse");
        
        if (getURL) {
            CFURLRef u = getURL(response);
            if (u) plist[@"URL"] = [(NSURL *)u absoluteString] ?: @"";
        }
        if (getMIME) {
            CFStringRef mime = getMIME(response);
            if (mime) plist[@"MIMEType"] = (NSString *)mime;
        }
        if (getLen) plist[@"ExpectedContentLength"] = @(getLen(response));
        if (getEnc) {
            CFStringRef enc = getEnc(response);
            if (enc) plist[@"TextEncodingName"] = (NSString *)enc;
        }
        if (getHTTP) {
            CFHTTPMessageRef msg = getHTTP(response);
            if (msg) {
                plist[@"StatusCode"] = @(CFHTTPMessageGetResponseStatusCode(msg));
                CFDictionaryRef hdrs = CFHTTPMessageCopyAllHeaderFields(msg);
                if (hdrs) {
                    plist[@"AllHeaderFields"] = (NSDictionary *)hdrs;
                    CFRelease(hdrs);
                }
            }
        }
        return (CFPropertyListRef)[plist copy];
    }
}

#pragma mark - 9. Asset Cache Locator & nsurlstoraged Entry Point (2)

typedef void (*CFACLocateCallback)(CFURLRef cachedURL, CFErrorRef error);

@interface _CFNBonjourCacheLocator : NSObject <NSNetServiceBrowserDelegate, NSNetServiceDelegate> {
@public
    NSNetServiceBrowser *_browser;
    NSNetService *_foundService;
    NSURL *_originURL;
    dispatch_queue_t _callbackQueue;
    void (^_completion)(CFURLRef, CFErrorRef);
    BOOL _completed;
}
@end

@implementation _CFNBonjourCacheLocator

- (void)finishWithURL:(CFURLRef)url error:(CFErrorRef)err {
    if (_completed) return;
    _completed = YES;
    [_browser stop];
    [_foundService stop];
    
    void (^cb)(CFURLRef, CFErrorRef) = _completion;
    dispatch_queue_t q = _callbackQueue;
    if (url) CFRetain(url);
    if (err) CFRetain(err);
    
    dispatch_async(q ? q : dispatch_get_main_queue(), ^{
        if (cb) cb(url, err);
        if (url) CFRelease(url);
        if (err) CFRelease(err);
    });
    [self autorelease];
}

- (void)netServiceBrowser:(NSNetServiceBrowser *)browser
           didFindService:(NSNetService *)service
               moreComing:(BOOL)moreComing {
    (void)browser; (void)moreComing;
    if (_foundService || _completed) return;
    _foundService = [service retain];
    _foundService.delegate = self;
    [_foundService resolveWithTimeout:1.5];
}

- (void)netServiceDidResolveAddress:(NSNetService *)sender {
    NSString *host = sender.hostName;
    NSInteger port = sender.port;
    if (host.length > 0 && port > 0 && _originURL) {
        NSString *path = [_originURL path] ?: @"/";
        NSString *query = [_originURL query];
        NSString *rewritten = [NSString stringWithFormat:@"http://%@:%ld%@?source=%@%@",
                               host, (long)port, path,
                               [[_originURL host] stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding] ?: @"",
                               query.length ? [@"&" stringByAppendingString:query] : @""];
        NSURL *cacheURL = [NSURL URLWithString:rewritten];
        [self finishWithURL:(CFURLRef)cacheURL error:NULL];
        return;
    }
    CFErrorRef err = CFErrorCreate(kCFAllocatorDefault, kCFErrorDomainPOSIX, ENOENT, NULL);
    [self finishWithURL:NULL error:err];
    CFRelease(err);
}

- (void)netService:(NSNetService *)sender didNotResolve:(NSDictionary *)errorDict {
    (void)sender; (void)errorDict;
    CFErrorRef err = CFErrorCreate(kCFAllocatorDefault, kCFErrorDomainPOSIX, ETIMEDOUT, NULL);
    [self finishWithURL:NULL error:err];
    CFRelease(err);
}

- (void)dealloc {
    [_browser release];
    [_foundService release];
    [_originURL release];
    if (_callbackQueue) dispatch_release(_callbackQueue);
    [_completion release];
    [super dealloc];
}

@end

AT_CFN_EXPORT void _CFACLocateCachingServer(CFURLRef url,
                                         CFTimeInterval timeout,
                                         CFDictionaryRef options,
                                         dispatch_queue_t queue,
                                         void (^completion)(CFURLRef cachedURL, CFErrorRef error))
{
    (void)options;
    if (!completion) return;
    if (!url) {
        CFErrorRef err = CFErrorCreate(kCFAllocatorDefault, kCFErrorDomainPOSIX, EINVAL, NULL);
        dispatch_async(queue ? queue : dispatch_get_main_queue(), ^{
            completion(NULL, err);
            CFRelease(err);
        });
        return;
    }
    
    // Perform a real Bonjour lookup for OS X Server Caching Service (_aaplcache._tcp.)
    // with a bounded timeout, falling back cleanly to origin if none exists on LAN.
    CFTimeInterval effectiveTimeout = (timeout > 0.0 && timeout < 5.0) ? timeout : 1.5;
    _CFNBonjourCacheLocator *locator = [[_CFNBonjourCacheLocator alloc] init];
    locator->_originURL = [(NSURL *)url copy];
    locator->_callbackQueue = queue ? (dispatch_retain(queue), queue) : NULL;
    locator->_completion = [completion copy];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        locator->_browser = [[NSNetServiceBrowser alloc] init];
        locator->_browser.delegate = locator;
        [locator->_browser searchForServicesOfType:@"_aaplcache._tcp." inDomain:@"local."];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(effectiveTimeout * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
                           if (!locator->_completed) {
                               CFErrorRef err = CFErrorCreate(kCFAllocatorDefault, kCFErrorDomainPOSIX, ENOENT, NULL);
                               [locator finishWithURL:NULL error:err];
                               CFRelease(err);
                           }
                       });
    });
}

AT_CFN_EXPORT int _nsurlstoraged_main(int argc, const char *argv[]) {
    (void)argc; (void)argv;
    @autoreleasepool {
        // Initialize shared cache backing and run loop until SIGINT/SIGTERM
        (void)[NSURLCache sharedURLCache];
        
        signal(SIGINT, SIG_IGN);
        signal(SIGTERM, SIG_IGN);
        
        CFRunLoopRef rl = CFRunLoopGetCurrent();
        dispatch_source_t sigInt = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGINT, 0, dispatch_get_main_queue());
        dispatch_source_t sigTerm = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGTERM, 0, dispatch_get_main_queue());
        
        void (^stopHandler)(void) = ^{
            CFRunLoopStop(rl);
        };
        dispatch_source_set_event_handler(sigInt, stopHandler);
        dispatch_source_set_event_handler(sigTerm, stopHandler);
        dispatch_resume(sigInt);
        dispatch_resume(sigTerm);
        
        CFRunLoopRun();
        
        dispatch_source_cancel(sigInt);
        dispatch_source_cancel(sigTerm);
        dispatch_release(sigInt);
        dispatch_release(sigTerm);
    }
    return 0;
}