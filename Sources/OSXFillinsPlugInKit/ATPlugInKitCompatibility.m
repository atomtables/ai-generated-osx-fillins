#import "ATPlugInKitCompatibility.h"

#import <stdarg.h>
#import <stdlib.h>
#import <string.h>

/* ========================================================================= */
/* NSString * const constants (81 symbols, __DATA,__const)                   */
/* ========================================================================= */

NSString * const PKAllowedPlugInsEntitlement = @"com.apple.private.pluginkit.allowed-plugins";
NSString * const PKAnnotationElectionKey = @"UserElection";
NSString * const PKAnnotationExtensionKey = @"Extension";
NSString * const PKAnnotationsFormKey = @"annotations";
NSString * const PKAttributesInfoKey = @"Attributes";
NSString * const PKAttributesInfoKey_L = @"attributes";
NSString * const PKAutoElectEntitlement = @"com.apple.private.pluginkit.auto-elect";
NSString * const PKBookmarkFormKey = @"bookmark";
NSString * const PKBundleInfoFormKey = @"bundleInfo";
NSString * const PKCleanTimeoutInfoKey = @"CleanTimeout";
NSString * const PKContainingPathFormKey = @"containingPath";
NSString * const PKDataAnnotationsKey = @"DataAnnotations";
NSString * const PKDataProtocol = @"com.apple.pluginkit.data";
NSString * const PKDedicatedInfoKey = @"Dedicated";
NSString * const PKDelegateInfoKey = @"NSExtensionPrincipalClass";
NSString * const PKEmbeddedCodeInfoKey = @"EmbeddedCode";
NSString * const PKEmbeddedProtocolInfoKey = @"EmbeddedProtocol";
NSString * const PKErrorKeyBusyPlugIns = @"PKErrorKeyBusyPlugIns";
NSString * const PKExclusionsPreferenceKey = @"Exclusions";
NSString * const PKExtensionsFormKey = @"extensions";
NSString * const PKFormatAttribute = @"NSExtensionFormat";
NSString * const PKHashFormKey = @"hash";
NSString * const PKHostEntitlementInfoKey = @"HostEntitlement";
NSString * const PKHubProtocolVersionFormKey = @"hubProtocolVersion";
NSString * const PKHubProtocolVersionInfoKey = @"HubProtocolVersion";
NSString * const PKHybridFormat = @"hybrid";
NSString * const PKIdentifierAttribute = @"NSExtensionIdentifier";
NSString * const PKIdentifierAttribute_L = @"nsExtensionIdentifier";
NSString * const PKIdentifierFormKey = @"identifier";
NSString * const PKInfoFormKey = @"info";
NSString * const PKLastModifiedFormKey = @"lastModified";
NSString * const PKLocalizedContainingNameFormKey = @"localizedContainingName";
NSString * const PKLocalizedNameFormKey = @"localizedName";
NSString * const PKLocalizedShortNameFormKey = @"localizedShortName";
NSString * const PKManagerContainingIdentifierKey = @"containingIdentifier";
NSString * const PKManagerContainingPathKey = @"containingPath";
NSString * const PKManagerEntitlement = @"com.apple.private.pluginkit.manager";
NSString * const PKManagerHostBundleIdentifierKey = @"hostBundleIdentifier";
NSString * const PKManagerHostPathKey = @"hostPath";
NSString * const PKManagerHostPidKey = @"hostPid";
NSString * const PKManagerPlugInBundleIdentifierKey = @"plugInBundleIdentifier";
NSString * const PKManagerPlugInPathKey = @"plugInPath";
NSString * const PKManagerPlugInVersionKey = @"plugInVersion";
NSString * const PKMultipleInfoKey = @"Multiple";
NSString * const PKOverrideEntitlement = @"com.apple.private.pluginkit.override";
NSString * const PKOverriderFormKey = @"overrider";
NSString * const PKOverridingFormKey = @"overriding";
NSString * const PKPassProxyInfoKey = @"PassProxy";
NSString * const PKPathFormKey = @"path";
NSString * const PKPlugInKitErrorDomain = @"PlugInKit";
NSString * const PKPlugInKitHostInfoKey = @"NSExtensionHost";
NSString * const PKPlugInKitInfoKey = @"PlugInKit";
NSString * const PKPlugInKitInfoKey_L = @"plugInKit";
NSString * const PKPlugInsFormKey = @"plugIns";
NSString * const PKPreferenceDomain = @"com.apple.pluginkit";
NSString * const PKPrepareExtensionsKey = @"extensions";
NSString * const PKPrepareHostProtocolKey = @"hostProtocol";
NSString * const PKPrepareIdentifierKey = @"identifier";
NSString * const PKPrepareUUIDKey = @"uuid";
NSString * const PKPrepareVersionKey = @"version";
NSString * const PKPrincipalClassInfoKey = @"NSExtensionPrincipalClass";
NSString * const PKProtocolAttribute = @"com.apple.protocol";
NSString * const PKProtocolAttribute_L = @"com.apple.protocol";
NSString * const PKProtocolInfoKey = @"Protocol";
NSString * const PKProtocolInfoKey_L = @"protocol";
NSString * const PKRequirementFormKey = @"requirement";
NSString * const PKSDKInfoKey = @"NSExtensionSDK";
NSString * const PKSDKInfoKey_L = @"nsExtensionSDK";
NSString * const PKSDKSpecInfoKey = @"NSExtensionSDKSpec";
NSString * const PKSharedResourcesInfoKey = @"SharedResources";
NSString * const PKStandardFormat = @"standard";
NSString * const PKSubsystemsInfoKey = @"Subsystems";
NSString * const PKSystemResidentFormKey = @"systemResident";
NSString * const PKURLFormKey = @"url";
NSString * const PKUUIDAttribute = @"NSExtensionUUID";
NSString * const PKUUIDFormKey = @"uuid";
NSString * const PKUsesEmbeddedInfoKey = @"UsesEmbedded";
NSString * const PKVersionAnnotationsKey = @"VersionAnnotations";
NSString * const PKVersionAttribute = @"NSExtensionVersion";
NSString * const PKVersionAttribute_L = @"nsExtensionVersion";
NSString * const PKVersionFormKey = @"version";

/* ========================================================================= */
/* const char [] daemon keys & notification (24 symbols, __TEXT,__const)     */
/* ========================================================================= */

const char PKDAccessRequest[] = "access";
const char PKDAddRequest[] = "add";
const char PKDAnnotateRequest[] = "annotate";
const char PKDAnnotationsKey[] = "annotations";
const char PKDBulkRequest[] = "bulk";
const char PKDConflictsKey[] = "conflicts";
const char PKDDataKey[] = "data";
const char PKDErrorCodeKey[] = "errorCode";
const char PKDErrorKey[] = "error";
const char PKDExtensionsKey[] = "extensions";
const char PKDFlagsKey[] = "flags";
const char PKDIdentifierKey[] = "identifier";
const char PKDLockdownRequest[] = "lockdown";
const char PKDMatchRequest[] = "match";
const char PKDMatchesKey[] = "matches";
const char PKDPathsKey[] = "paths";
const char PKDReadyRequest[] = "ready";
const char PKDReceiptRequest[] = "receipt";
const char PKDRemoveRequest[] = "remove";
const char PKDRequestKey[] = "request";
const char PKDRulesKey[] = "rules";
const char PKDUUIDKey[] = "uuid";
const char PKDVersionKey[] = "version";
const char PKNotifyAnnotationChange[] = "com.apple.pluginkit.annotation-change";

/* ========================================================================= */
/* Exported C Functions (8 symbols, __TEXT,__text)                           */
/* ========================================================================= */

NSError *pkError(NSInteger code, NSString *reason)
{
    NSDictionary *info = nil;
    if (reason != nil) {
        info = @{ NSLocalizedDescriptionKey : reason };
    }
    return [NSError errorWithDomain:PKPlugInKitErrorDomain code:code userInfo:info];
}

NSError *pkErrorf(NSInteger code, NSString *format, ...)
{
    NSString *reason = nil;
    if (format != nil) {
        va_list args;
        va_start(args, format);
        reason = [[NSString alloc] initWithFormat:format arguments:args];
        va_end(args);
    }
    return pkError(code, reason);
}

void pkAugmentInterface(NSXPCInterface *interface, id protocolObject, id otherProtocol, id options)
{
    (void)interface;
    (void)protocolObject;
    (void)otherProtocol;
    (void)options;
}

id pkFindProtocol(NSString *name)
{
    if (name.length == 0) {
        return nil;
    }
    return NSProtocolFromString(name);
}

NSDictionary *pkFindProtocols(NSArray *names)
{
    NSMutableDictionary *result = [NSMutableDictionary dictionary];
    for (id item in names) {
        if ([item isKindOfClass:[NSString class]]) {
            id proto = pkFindProtocol((NSString *)item);
            if (proto != nil) {
                [result setObject:proto forKey:item];
            }
        }
    }
    return result;
}

char *pkIssueSandboxExtension(NSString *path, NSString *extensionClass, NSInteger flags)
{
    (void)path;
    (void)extensionClass;
    (void)flags;
    return NULL;
}

xpc_object_t xpc_dictionary_get_array(xpc_object_t xdict, const char *key)
{
    if (xdict == NULL || key == NULL || xpc_get_type(xdict) != XPC_TYPE_DICTIONARY) {
        return NULL;
    }
    xpc_object_t val = xpc_dictionary_get_value(xdict, key);
    if (val != NULL && xpc_get_type(val) == XPC_TYPE_ARRAY) {
        return val;
    }
    return NULL;
}

xpc_object_t xpc_dictionary_get_dictionary(xpc_object_t xdict, const char *key)
{
    if (xdict == NULL || key == NULL || xpc_get_type(xdict) != XPC_TYPE_DICTIONARY) {
        return NULL;
    }
    xpc_object_t val = xpc_dictionary_get_value(xdict, key);
    if (val != NULL && xpc_get_type(val) == XPC_TYPE_DICTIONARY) {
        return val;
    }
    return NULL;
}

/* ========================================================================= */
/* Objective-C Classes (13 classes matching OS X 10.10 ABI)                  */
/* ========================================================================= */

@implementation PKPlugInCore

- (instancetype)initWithForm:(NSDictionary *)form
{
    self = [super init];
    if (self != nil && [form isKindOfClass:[NSDictionary class]]) {
        _identifier = [form objectForKey:PKIdentifierFormKey];
        _originalIdentifier = _identifier;
        _bundleInfoDictionary = [form objectForKey:PKBundleInfoFormKey];
        _plugInDictionary = [form objectForKey:PKInfoFormKey];
        _annotations = [form objectForKey:PKAnnotationsFormKey];
        id pathObj = [form objectForKey:PKPathFormKey];
        if ([pathObj isKindOfClass:[NSString class]]) {
            _url = [NSURL fileURLWithPath:(NSString *)pathObj];
        }
        id containingObj = [form objectForKey:PKContainingPathFormKey];
        if ([containingObj isKindOfClass:[NSString class]]) {
            _containingUrl = [NSURL fileURLWithPath:(NSString *)containingObj];
        }
        id uuidObj = [form objectForKey:PKUUIDFormKey];
        if ([uuidObj isKindOfClass:[NSUUID class]]) {
            _uuid = uuidObj;
        } else if ([uuidObj isKindOfClass:[NSString class]]) {
            _uuid = [[NSUUID alloc] initWithUUIDString:(NSString *)uuidObj];
        }
        _localizedName = [form objectForKey:PKLocalizedNameFormKey];
        _localizedShortName = [form objectForKey:PKLocalizedShortNameFormKey];
        _localizedContainingName = [form objectForKey:PKLocalizedContainingNameFormKey];
    }
    return self;
}

- (NSString *)version
{
    NSString *ver = [_bundleInfoDictionary objectForKey:@"CFBundleShortVersionString"];
    if (ver.length == 0) {
        ver = [_bundleInfoDictionary objectForKey:@"CFBundleVersion"];
    }
    return ver ?: @"0";
}

- (NSString *)path
{
    return _url.path;
}

- (NSDictionary *)ATPlugInDict
{
    NSDictionary *dict = [_plugInDictionary objectForKey:PKPlugInKitInfoKey];
    if ([dict isKindOfClass:[NSDictionary class]]) {
        return dict;
    }
    dict = [_bundleInfoDictionary objectForKey:PKPlugInKitInfoKey];
    if ([dict isKindOfClass:[NSDictionary class]]) {
        return dict;
    }
    dict = [_plugInDictionary objectForKey:@"NSExtension"];
    if ([dict isKindOfClass:[NSDictionary class]]) {
        return dict;
    }
    dict = [_bundleInfoDictionary objectForKey:@"NSExtension"];
    if ([dict isKindOfClass:[NSDictionary class]]) {
        return dict;
    }
    return nil;
}

- (NSString *)protocolSpec
{
    NSDictionary *pkDict = [self ATPlugInDict];
    NSString *proto = [pkDict objectForKey:PKProtocolInfoKey];
    if (![proto isKindOfClass:[NSString class]] || proto.length == 0) {
        proto = [pkDict objectForKey:@"NSExtensionPointIdentifier"];
    }
    return proto;
}

- (NSDictionary *)attributes
{
    NSDictionary *pkDict = [self ATPlugInDict];
    NSDictionary *attrs = [pkDict objectForKey:PKAttributesInfoKey];
    if ([attrs isKindOfClass:[NSDictionary class]]) {
        return attrs;
    }
    attrs = [pkDict objectForKey:@"NSExtensionAttributes"];
    if ([attrs isKindOfClass:[NSDictionary class]]) {
        return attrs;
    }
    return @{};
}

- (NSString *)sdkSpec
{
    return [[self ATPlugInDict] objectForKey:PKSDKSpecInfoKey];
}

- (BOOL)isAppExtension { return NO; }
- (BOOL)isMultiplexed { return NO; }
- (BOOL)isHybrid { return NO; }
- (BOOL)isDedicated { return NO; }
- (BOOL)isData { return NO; }

@end

@implementation PKHostPlugIn

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _active = NO;
        _useCount = 0;
        _userElection = 0;
    }
    return self;
}

- (void)beginUsing:(void (^)(NSError *error))subsystemInitialized
{
    if (_embeddedBundle != nil) {
        @synchronized(self) {
            _active = YES;
            _useCount++;
        }
        if (subsystemInitialized != nil) {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                subsystemInitialized(nil);
            });
        }
        return;
    }
    if (subsystemInitialized != nil) {
        subsystemInitialized(pkError(-1, @"PlugInKit daemon (pkd) is unavailable on OS X 10.9 Mavericks."));
    }
}

- (BOOL)beginUsingWithError:(NSError **)error
{
    if (_embeddedBundle != nil) {
        @synchronized(self) {
            _active = YES;
            _useCount++;
        }
        return YES;
    }
    if (error != NULL) {
        *error = pkError(-1, @"PlugInKit daemon (pkd) is unavailable on OS X 10.9 Mavericks.");
    }
    return NO;
}

- (void)endUsing:(void (^)(NSError *error))subsystemTerminated
{
    @synchronized(self) {
        if (_useCount > 0) {
            _useCount--;
        }
        if (_useCount == 0) {
            _active = NO;
        }
    }
    if (subsystemTerminated != nil) {
        subsystemTerminated(nil);
    }
}

- (BOOL)endUsingWithError:(NSError **)error
{
    (void)error;
    @synchronized(self) {
        if (_useCount > 0) {
            _useCount--;
        }
        if (_useCount == 0) {
            _active = NO;
        }
    }
    return YES;
}

- (BOOL)useBundle:(NSString *)bundle error:(NSError **)error
{
    (void)bundle;
    if (error != NULL) {
        *error = pkError(-1, @"PlugInKit daemon (pkd) is unavailable on OS X 10.9 Mavericks.");
    }
    return NO;
}

@end

@implementation PKHostDefaults

- (instancetype)initWithPlugIn:(PKHostPlugIn *)plugIn
{
    (void)plugIn;
    return [super init];
}

@end

@implementation PKServiceDefaults

- (instancetype)initWithPersonality:(PKPlugInCore *)personality
{
    (void)personality;
    return [super init];
}

@end

@implementation PKServicePersonality
@end

@implementation PKBundle {
    NSBundle *_bundle;
    NSString *_supportPath;
}

- (instancetype)initWithURL:(NSURL *)url
{
    self = [super init];
    if (self != nil && url != nil) {
        _bundle = [NSBundle bundleWithURL:url];
        _supportPath = url.path;
    }
    return self;
}

- (instancetype)initWithPath:(NSString *)path
{
    if (path == nil) {
        return nil;
    }
    return [self initWithURL:[NSURL fileURLWithPath:path]];
}

- (instancetype)initWithExecutableURL:(NSURL *)url
{
    return [self initWithURL:url];
}

- (instancetype)initWithExecutablePath:(NSString *)path
{
    return [self initWithPath:path];
}

- (NSURL *)url { return _bundle.bundleURL; }
- (NSString *)path { return _bundle.bundlePath ?: _supportPath; }
- (NSString *)supportPath { return _supportPath; }
- (NSString *)executablePath { return _bundle.executablePath; }
- (NSString *)plugInsPath { return _bundle.builtInPlugInsPath; }
- (NSString *)bundleIdentifier { return _bundle.bundleIdentifier; }
- (NSDictionary *)infoDictionary { return _bundle.infoDictionary ?: @{}; }
- (id)bundleInfoDictionary { return [self infoDictionary]; }

@end

@implementation PKDaemonClient

+ (instancetype)convertToXPC:(id)object
{
    (void)object;
    return nil;
}

- (instancetype)initWithServiceName:(const char *)serviceName
{
    (void)serviceName;
    self = [super init];
    if (self != nil) {
        _replyQueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    }
    return self;
}

- (void)addPlugIns:(NSArray *)paths reply:(void (^)(id reply))reply
{
    (void)paths;
    if (reply != nil) reply(nil);
}

- (void)removePlugIns:(NSArray *)paths reply:(void (^)(id reply))reply
{
    (void)paths;
    if (reply != nil) reply(nil);
}

- (void)matchPlugIns:(NSDictionary *)rules flags:(NSUInteger)flags reply:(void (^)(id reply))reply
{
    (void)rules;
    (void)flags;
    if (reply != nil) reply(nil);
}

- (void)readyPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags reply:(void (^)(id reply))reply
{
    (void)plugIns;
    (void)flags;
    if (reply != nil) reply(nil);
}

- (void)accessPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags reply:(void (^)(id reply))reply
{
    (void)plugIns;
    (void)flags;
    if (reply != nil) reply(nil);
}

- (void)setPluginAnnotations:(NSUUID *)uuid annotations:(NSDictionary *)annotations reply:(void (^)(id reply))reply
{
    (void)uuid;
    (void)annotations;
    if (reply != nil) reply(nil);
}

- (void)bulkPlugins:(NSUInteger)flags reply:(void (^)(id reply))reply
{
    (void)flags;
    if (reply != nil) reply(nil);
}

@end

@implementation PKDiscoveryDriver {
    BOOL _cancelled;
}

- (instancetype)initWithAttributesDictionary:(NSDictionary *)attributes
                                       flags:(NSUInteger)flags
                                      report:(void (^)(NSArray *plugIns, NSError *error))report
{
    self = [super init];
    if (self != nil) {
        _attributes = [attributes copy];
        _flags = flags;
        _report = [report copy];
        _cancelled = NO;
    }
    return self;
}

- (void)cancel
{
    _cancelled = YES;
    _report = nil;
}

@end

@implementation PKHost {
    NSMutableDictionary *_discoveredPlugInsByPath;
}

+ (instancetype)defaultHost
{
    static PKHost *sharedHost = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedHost = [[PKHost alloc] init];
    });
    return sharedHost;
}

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _activePlugIns = @{};
        _activeOneShots = @{};
        _discoveredPlugInsByPath = [[NSMutableDictionary alloc] init];
    }
    return self;
}

- (BOOL)ATMatchesAttributes:(NSDictionary *)requested
              againstPlugIn:(NSDictionary *)bundleInfo
                 plugInDict:(NSDictionary *)pkDict
                 attributes:(NSDictionary *)plugAttrs
{
    if (requested.count == 0) {
        return YES;
    }
    for (id key in requested) {
        if (![key isKindOfClass:[NSString class]]) {
            continue;
        }
        NSString *k = (NSString *)key;
        id want = [requested objectForKey:k];
        id got = [plugAttrs objectForKey:k];
        if (got == nil) {
            if ([k isEqualToString:PKProtocolAttribute] || [k isEqualToString:@"NSExtensionPointName"]) {
                got = [pkDict objectForKey:@"NSExtensionPointIdentifier"] ?: [pkDict objectForKey:PKProtocolInfoKey];
            } else if ([k isEqualToString:PKIdentifierAttribute] || [k isEqualToString:@"NSExtensionIdentifier"]) {
                got = [bundleInfo objectForKey:@"CFBundleIdentifier"];
            } else if ([k isEqualToString:PKVersionAttribute] || [k isEqualToString:@"NSExtensionVersion"]) {
                got = [bundleInfo objectForKey:@"CFBundleShortVersionString"] ?: [bundleInfo objectForKey:@"CFBundleVersion"];
            }
        }
        if (got == nil) {
            return NO;
        }
        if (want != nil && ![want isEqual:got]) {
            NSString *wantStr = [want description];
            NSString *gotStr = [got description];
            if (![wantStr isEqualToString:gotStr]) {
                return NO;
            }
        }
    }
    return YES;
}

- (NSArray *)ATScanPlugInsForAttributes:(NSDictionary *)attributes
{
    NSFileManager *fm = [NSFileManager defaultManager];
    NSBundle *mainBundle = [NSBundle mainBundle];
    NSMutableArray *searchDirs = [NSMutableArray array];

    NSString *builtIn = [mainBundle builtInPlugInsPath];
    if (builtIn.length > 0) {
        [searchDirs addObject:[builtIn stringByStandardizingPath]];
    }
    NSString *bundlePlugIns = [[mainBundle bundlePath] stringByAppendingPathComponent:@"Contents/PlugIns"];
    if (bundlePlugIns.length > 0) {
        NSString *std = [bundlePlugIns stringByStandardizingPath];
        if (![searchDirs containsObject:std]) {
            [searchDirs addObject:std];
        }
    }

    NSMutableArray *matches = [NSMutableArray array];
    NSMutableSet *seenPaths = [NSMutableSet set];

    for (NSString *rootDir in searchDirs) {
        BOOL isDir = NO;
        if (![fm fileExistsAtPath:rootDir isDirectory:&isDir] || !isDir) {
            continue;
        }
        NSDirectoryEnumerator *en = [fm enumeratorAtPath:rootDir];
        NSString *rel = nil;
        while ((rel = [en nextObject]) != nil) {
            NSString *ext = [[rel pathExtension] lowercaseString];
            if (![ext isEqualToString:@"pluginkit"] && ![ext isEqualToString:@"appex"]) {
                continue;
            }
            [en skipDescendants];
            NSString *plugPath = [[rootDir stringByAppendingPathComponent:rel] stringByStandardizingPath];
            if ([seenPaths containsObject:plugPath]) {
                continue;
            }
            [seenPaths addObject:plugPath];

            NSString *plistPath = [plugPath stringByAppendingPathComponent:@"Contents/Info.plist"];
            NSDictionary *info = [NSDictionary dictionaryWithContentsOfFile:plistPath];
            if (![info isKindOfClass:[NSDictionary class]]) {
                continue;
            }

            NSDictionary *pkDict = [info objectForKey:PKPlugInKitInfoKey];
            if (![pkDict isKindOfClass:[NSDictionary class]]) {
                pkDict = [info objectForKey:@"NSExtension"];
            }
            if (![pkDict isKindOfClass:[NSDictionary class]]) {
                continue;
            }
            NSDictionary *plugAttrs = [pkDict objectForKey:PKAttributesInfoKey];
            if (![plugAttrs isKindOfClass:[NSDictionary class]]) {
                plugAttrs = [pkDict objectForKey:@"NSExtensionAttributes"];
            }
            if (![plugAttrs isKindOfClass:[NSDictionary class]]) {
                plugAttrs = @{};
            }

            if (![self ATMatchesAttributes:attributes
                             againstPlugIn:info
                                plugInDict:pkDict
                                attributes:plugAttrs]) {
                continue;
            }

            PKHostPlugIn *plug = nil;
            @synchronized(_discoveredPlugInsByPath) {
                plug = [_discoveredPlugInsByPath objectForKey:plugPath];
                if (plug == nil) {
                    plug = [[PKHostPlugIn alloc] init];
                    NSString *ident = [info objectForKey:@"CFBundleIdentifier"] ?: [plugPath lastPathComponent];
                    plug.identifier = ident;
                    plug.originalIdentifier = ident;
                    plug.url = [NSURL fileURLWithPath:plugPath isDirectory:YES];
                    plug.containingUrl = [mainBundle bundleURL];
                    plug.containingBundleIdentifier = [mainBundle bundleIdentifier];
                    plug.bundleInfoDictionary = info;
                    plug.plugInDictionary = info;
                    plug.uuid = [NSUUID UUID];
                    plug.localizedName = [info objectForKey:@"CFBundleDisplayName"] ?: [info objectForKey:@"CFBundleName"] ?: ident;
                    plug.localizedShortName = [info objectForKey:@"CFBundleName"] ?: ident;
                    plug.localizedContainingName = [[mainBundle infoDictionary] objectForKey:@"CFBundleName"];

                    NSString *embeddedCode = [pkDict objectForKey:PKEmbeddedCodeInfoKey];
                    if ([embeddedCode isKindOfClass:[NSString class]] && embeddedCode.length > 0) {
                        NSString *cand1 = [[plugPath stringByAppendingPathComponent:@"Contents/PlugIns"]
                                           stringByAppendingPathComponent:embeddedCode];
                        NSString *cand2 = [plugPath stringByAppendingPathComponent:embeddedCode];
                        NSString *embPath = nil;
                        if ([fm fileExistsAtPath:cand1]) {
                            embPath = cand1;
                        } else if ([fm fileExistsAtPath:cand2]) {
                            embPath = cand2;
                        }
                        if (embPath != nil) {
                            plug.embeddedBundle = [NSBundle bundleWithPath:embPath];
                        }
                    }

                    [_discoveredPlugInsByPath setObject:plug forKey:plugPath];
                }
            }
            [matches addObject:plug];
        }
    }
    return matches;
}

- (void)discoverPlugInsForAttributes:(NSDictionary *)attributes
                               flags:(NSUInteger)flags
                               found:(void (^)(NSArray *plugIns, NSError *error))found
{
    (void)flags;
    if (found == nil) {
        return;
    }
    NSDictionary *reqCopy = [attributes copy];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSArray *matches = [self ATScanPlugInsForAttributes:reqCopy];
        found(matches ?: @[], nil);
    });
}

- (id)continuouslyDiscoverPlugInsForAttributes:(NSDictionary *)attributes
                                         flags:(NSUInteger)flags
                                         found:(void (^)(NSArray *plugIns, NSError *error))found
{
    PKDiscoveryDriver *driver = [[PKDiscoveryDriver alloc] initWithAttributesDictionary:attributes
                                                                                  flags:flags
                                                                                 report:found];
    if (found != nil) {
        NSDictionary *reqCopy = [attributes copy];
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            NSArray *matches = [self ATScanPlugInsForAttributes:reqCopy];
            void (^report)(NSArray *, NSError *) = driver.report;
            if (report != nil) {
                report(matches ?: @[], nil);
            }
        });
    }
    return driver;
}

- (void)cancelPlugInDiscovery:(id)driver
{
    if ([driver respondsToSelector:@selector(cancel)]) {
        [driver cancel];
    }
}

- (PKHostPlugIn *)findPlugInByUUID:(NSUUID *)uuid { (void)uuid; return nil; }
- (PKHostPlugIn *)findPlugInByPathURL:(NSURL *)url { (void)url; return nil; }
- (PKHostPlugIn *)activePlugInForIdentifier:(NSString *)identifier { (void)identifier; return nil; }

- (void)accessPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags with:(void (^)(NSError *error))completion
{
    (void)plugIns;
    (void)flags;
    if (completion != nil) completion(nil);
}

- (void)readyPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags with:(void (^)(NSError *error))completion
{
    (void)plugIns;
    (void)flags;
    if (completion != nil) completion(nil);
}

- (void)activatePlugIn:(PKHostPlugIn *)plugIn { (void)plugIn; }
- (void)deactivatePlugIn:(PKHostPlugIn *)plugIn { (void)plugIn; }
- (void)setElection:(NSInteger)election forPlugIn:(PKHostPlugIn *)plugIn { (void)election; (void)plugIn; }
- (void)setExtensionState:(NSDictionary *)state forPlugIn:(PKHostPlugIn *)plugIn { (void)state; (void)plugIn; }

@end

@implementation PKManager

+ (instancetype)defaultManager
{
    static PKManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedManager = [[PKManager alloc] init];
    });
    return sharedManager;
}

- (NSString *)containingAppForPlugInWithPid:(pid_t)pid { (void)pid; return nil; }
- (NSString *)containingAppForExtensionProperties:(NSDictionary *)properties { (void)properties; return nil; }
- (NSDictionary *)informationForPlugInWithPid:(pid_t)pid { (void)pid; return nil; }

- (void)registerPlugInAtURL:(NSURL *)url result:(void (^)(NSError *error))result
{
    (void)url;
    if (result != nil) result(nil);
}

- (void)unregisterPlugInAtURL:(NSURL *)url result:(void (^)(NSError *error))result
{
    (void)url;
    if (result != nil) result(nil);
}

- (void)registerPlugInsInBundle:(NSURL *)url result:(void (^)(NSError *error))result
{
    (void)url;
    if (result != nil) result(nil);
}

- (void)unregisterPlugInsInBundle:(NSURL *)url result:(void (^)(NSError *error))result
{
    (void)url;
    if (result != nil) result(nil);
}

- (void)holdPlugInsInApplication:(NSURL *)url result:(void (^)(id token, NSError *error))result
{
    (void)url;
    if (result != nil) result(nil, nil);
}

- (void)releaseHold:(id)token { (void)token; }

- (void)forceHoldPlugIn:(id<PKPlugIn>)plugIn result:(void (^)(id token, NSError *error))result
{
    (void)plugIn;
    if (result != nil) result(nil, nil);
}

@end

@implementation PKSandboxExtension

- (instancetype)initWithExtension:(NSString *)token
{
    self = [super init];
    if (self != nil) {
        _token = [token copy];
        _handle = -1;
    }
    return self;
}

- (void)consume {}
- (void)expel { _handle = -1; }

@end

@implementation PKService

+ (instancetype)defaultService
{
    static PKService *sharedService = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedService = [[PKService alloc] init];
    });
    return sharedService;
}

+ (void)main
{
    [[PKService defaultService] run];
}

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _personalities = @{};
        __sync = dispatch_queue_create("com.apple.pluginkit.service", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (void)run {}
- (void)registerPersonality:(PKServicePersonality *)personality { (void)personality; }
- (BOOL)unregisterPersonality:(PKServicePersonality *)personality { (void)personality; return NO; }

@end

@implementation PKXPCObject

+ (BOOL)supportsSecureCoding { return YES; }

+ (instancetype)object:(xpc_object_t)object
{
    return [[self alloc] initWithObject:object];
}

- (instancetype)initWithObject:(xpc_object_t)object
{
    self = [super init];
    if (self != nil) {
        _object = object;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    (void)coder;
    return [super init];
}

- (void)encodeWithCoder:(NSCoder *)coder
{
    (void)coder;
}

@end
