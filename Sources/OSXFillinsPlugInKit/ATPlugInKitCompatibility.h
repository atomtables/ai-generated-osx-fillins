#import <Foundation/Foundation.h>
#import <xpc/xpc.h>

#ifdef __cplusplus
extern "C" {
#endif

/* ========================================================================= */
/* Error domain & constants (NSString * const, __DATA,__const)               */
/* ========================================================================= */

extern NSString * const PKAllowedPlugInsEntitlement;
extern NSString * const PKAnnotationElectionKey;
extern NSString * const PKAnnotationExtensionKey;
extern NSString * const PKAnnotationsFormKey;
extern NSString * const PKAttributesInfoKey;
extern NSString * const PKAttributesInfoKey_L;
extern NSString * const PKAutoElectEntitlement;
extern NSString * const PKBookmarkFormKey;
extern NSString * const PKBundleInfoFormKey;
extern NSString * const PKCleanTimeoutInfoKey;
extern NSString * const PKContainingPathFormKey;
extern NSString * const PKDataAnnotationsKey;
extern NSString * const PKDataProtocol;
extern NSString * const PKDedicatedInfoKey;
extern NSString * const PKDelegateInfoKey;
extern NSString * const PKEmbeddedCodeInfoKey;
extern NSString * const PKEmbeddedProtocolInfoKey;
extern NSString * const PKErrorKeyBusyPlugIns;
extern NSString * const PKExclusionsPreferenceKey;
extern NSString * const PKExtensionsFormKey;
extern NSString * const PKFormatAttribute;
extern NSString * const PKHashFormKey;
extern NSString * const PKHostEntitlementInfoKey;
extern NSString * const PKHubProtocolVersionFormKey;
extern NSString * const PKHubProtocolVersionInfoKey;
extern NSString * const PKHybridFormat;
extern NSString * const PKIdentifierAttribute;
extern NSString * const PKIdentifierAttribute_L;
extern NSString * const PKIdentifierFormKey;
extern NSString * const PKInfoFormKey;
extern NSString * const PKLastModifiedFormKey;
extern NSString * const PKLocalizedContainingNameFormKey;
extern NSString * const PKLocalizedNameFormKey;
extern NSString * const PKLocalizedShortNameFormKey;
extern NSString * const PKManagerContainingIdentifierKey;
extern NSString * const PKManagerContainingPathKey;
extern NSString * const PKManagerEntitlement;
extern NSString * const PKManagerHostBundleIdentifierKey;
extern NSString * const PKManagerHostPathKey;
extern NSString * const PKManagerHostPidKey;
extern NSString * const PKManagerPlugInBundleIdentifierKey;
extern NSString * const PKManagerPlugInPathKey;
extern NSString * const PKManagerPlugInVersionKey;
extern NSString * const PKMultipleInfoKey;
extern NSString * const PKOverrideEntitlement;
extern NSString * const PKOverriderFormKey;
extern NSString * const PKOverridingFormKey;
extern NSString * const PKPassProxyInfoKey;
extern NSString * const PKPathFormKey;
extern NSString * const PKPlugInKitErrorDomain;
extern NSString * const PKPlugInKitHostInfoKey;
extern NSString * const PKPlugInKitInfoKey;
extern NSString * const PKPlugInKitInfoKey_L;
extern NSString * const PKPlugInsFormKey;
extern NSString * const PKPreferenceDomain;
extern NSString * const PKPrepareExtensionsKey;
extern NSString * const PKPrepareHostProtocolKey;
extern NSString * const PKPrepareIdentifierKey;
extern NSString * const PKPrepareUUIDKey;
extern NSString * const PKPrepareVersionKey;
extern NSString * const PKPrincipalClassInfoKey;
extern NSString * const PKProtocolAttribute;
extern NSString * const PKProtocolAttribute_L;
extern NSString * const PKProtocolInfoKey;
extern NSString * const PKProtocolInfoKey_L;
extern NSString * const PKRequirementFormKey;
extern NSString * const PKSDKInfoKey;
extern NSString * const PKSDKInfoKey_L;
extern NSString * const PKSDKSpecInfoKey;
extern NSString * const PKSharedResourcesInfoKey;
extern NSString * const PKStandardFormat;
extern NSString * const PKSubsystemsInfoKey;
extern NSString * const PKSystemResidentFormKey;
extern NSString * const PKURLFormKey;
extern NSString * const PKUUIDAttribute;
extern NSString * const PKUUIDFormKey;
extern NSString * const PKUsesEmbeddedInfoKey;
extern NSString * const PKVersionAnnotationsKey;
extern NSString * const PKVersionAttribute;
extern NSString * const PKVersionAttribute_L;
extern NSString * const PKVersionFormKey;

/* ========================================================================= */
/* Daemon XPC keys & notification names (const char [], __TEXT,__const)      */
/* ========================================================================= */

extern const char PKDAccessRequest[];
extern const char PKDAddRequest[];
extern const char PKDAnnotateRequest[];
extern const char PKDAnnotationsKey[];
extern const char PKDBulkRequest[];
extern const char PKDConflictsKey[];
extern const char PKDDataKey[];
extern const char PKDErrorCodeKey[];
extern const char PKDErrorKey[];
extern const char PKDExtensionsKey[];
extern const char PKDFlagsKey[];
extern const char PKDIdentifierKey[];
extern const char PKDLockdownRequest[];
extern const char PKDMatchRequest[];
extern const char PKDMatchesKey[];
extern const char PKDPathsKey[];
extern const char PKDReadyRequest[];
extern const char PKDReceiptRequest[];
extern const char PKDRemoveRequest[];
extern const char PKDRequestKey[];
extern const char PKDRulesKey[];
extern const char PKDUUIDKey[];
extern const char PKDVersionKey[];
extern const char PKNotifyAnnotationChange[];

/* ========================================================================= */
/* Exported C Functions (__TEXT,__text)                                      */
/* ========================================================================= */

NSError *pkError(NSInteger code, NSString *reason);
NSError *pkErrorf(NSInteger code, NSString *format, ...) NS_FORMAT_FUNCTION(2, 3);
void pkAugmentInterface(NSXPCInterface *interface, id protocolObject, id otherProtocol, id options);
id pkFindProtocol(NSString *name);
NSDictionary *pkFindProtocols(NSArray *names);
char *pkIssueSandboxExtension(NSString *path, NSString *extensionClass, NSInteger flags);
xpc_object_t xpc_dictionary_get_array(xpc_object_t xdict, const char *key);
xpc_object_t xpc_dictionary_get_dictionary(xpc_object_t xdict, const char *key);

#ifdef __cplusplus
}
#endif

/* ========================================================================= */
/* Exported Objective-C Classes (13 classes matching OS X 10.10 ABI)         */
/* ========================================================================= */

@protocol PKPlugIn <NSObject>
@optional
@property (readonly) NSString *identifier;
@property (readonly) NSString *version;
@property (readonly) NSURL *url;
@property (readonly) NSURL *containingUrl;
@property (readonly) NSString *containingBundleIdentifier;
@property (readonly) NSDictionary *bundleInfoDictionary;
@property (readonly) NSDictionary *plugInDictionary;
@property (readonly) NSDictionary *attributes;
@property (readonly) NSString *localizedName;
@property (readonly) NSString *localizedShortName;
@property (readonly) NSString *localizedContainingName;
@property (readonly) NSUUID *uuid;
@property (readonly) BOOL active;
@property (readonly) NSInteger userElection;
- (void)beginUsing:(void (^)(NSError *error))subsystemInitialized;
- (void)endUsing:(void (^)(NSError *error))subsystemTerminated;
- (BOOL)useBundle:(NSString *)bundle error:(NSError **)error;
@end

@interface PKPlugInCore : NSObject
@property (retain) NSString *identifier;
@property (retain) NSString *originalIdentifier;
@property (retain) NSURL *url;
@property (retain) NSURL *containingUrl;
@property (retain) NSString *containingBundleIdentifier;
@property (retain) NSDictionary *bundleInfoDictionary;
@property (retain) NSDictionary *plugInDictionary;
@property (retain) NSDictionary *annotations;
@property (retain) NSUUID *uuid;
@property (retain) NSDate *lastModifiedDate;
@property (retain) NSString *localizedName;
@property (retain) NSString *localizedShortName;
@property (retain) NSString *localizedContainingName;
@property (readonly) NSString *version;
@property (readonly) NSString *path;
@property (readonly) NSString *protocolSpec;
@property (readonly) NSDictionary *attributes;
@property (readonly) NSString *sdkSpec;
@property (readonly) BOOL isAppExtension;
@property (readonly) BOOL isMultiplexed;
@property (readonly) BOOL isHybrid;
@property (readonly) BOOL isDedicated;
@property (readonly) BOOL isData;
- (instancetype)initWithForm:(NSDictionary *)form;
@end

@interface PKHostPlugIn : PKPlugInCore <PKPlugIn>
@property (readonly) BOOL active;
@property (readonly) NSInteger useCount;
@property (readwrite) NSInteger userElection;
@property (copy) void (^notificationBlock)(id<PKPlugIn> plugIn, NSUInteger state);
@property (retain) NSBundle *embeddedBundle;
@property (readonly) id embeddedPrincipal;
@property (readonly) id plugInPrincipal;
@property (readonly) NSXPCConnection *pluginConnection;
- (void)beginUsing:(void (^)(NSError *error))subsystemInitialized;
- (BOOL)beginUsingWithError:(NSError **)error;
- (void)endUsing:(void (^)(NSError *error))subsystemTerminated;
- (BOOL)endUsingWithError:(NSError **)error;
- (BOOL)useBundle:(NSString *)bundle error:(NSError **)error;
@end

@interface PKHostDefaults : NSUserDefaults
- (instancetype)initWithPlugIn:(PKHostPlugIn *)plugIn;
@end

@interface PKServiceDefaults : NSUserDefaults
- (instancetype)initWithPersonality:(PKPlugInCore *)personality;
@end

@interface PKServicePersonality : PKPlugInCore
@property (readonly) NSXPCConnection *connection;
@property (readonly) id plugInPrincipal;
@property (readonly) id embeddedPrincipal;
@property (readonly) NSUserDefaults *preferences;
@end

@interface PKBundle : NSObject
@property (readonly) NSURL *url;
@property (readonly) NSString *path;
@property (readonly) NSString *supportPath;
@property (readonly) NSString *executablePath;
@property (readonly) NSString *plugInsPath;
@property (readonly) NSString *bundleIdentifier;
@property (readonly) NSDictionary *infoDictionary;
- (instancetype)initWithURL:(NSURL *)url;
- (instancetype)initWithPath:(NSString *)path;
- (instancetype)initWithExecutableURL:(NSURL *)url;
- (instancetype)initWithExecutablePath:(NSString *)path;
- (id)bundleInfoDictionary;
@end

@interface PKDaemonClient : NSObject
@property (retain) dispatch_queue_t replyQueue;
+ (instancetype)convertToXPC:(id)object;
- (instancetype)initWithServiceName:(const char *)serviceName;
- (void)addPlugIns:(NSArray *)paths reply:(void (^)(id reply))reply;
- (void)removePlugIns:(NSArray *)paths reply:(void (^)(id reply))reply;
- (void)matchPlugIns:(NSDictionary *)rules flags:(NSUInteger)flags reply:(void (^)(id reply))reply;
- (void)readyPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags reply:(void (^)(id reply))reply;
- (void)accessPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags reply:(void (^)(id reply))reply;
- (void)setPluginAnnotations:(NSUUID *)uuid annotations:(NSDictionary *)annotations reply:(void (^)(id reply))reply;
- (void)bulkPlugins:(NSUInteger)flags reply:(void (^)(id reply))reply;
@end

@interface PKDiscoveryDriver : NSObject
@property (retain) NSDictionary *attributes;
@property (assign) NSUInteger flags;
@property (copy) void (^report)(NSArray *plugIns, NSError *error);
- (instancetype)initWithAttributesDictionary:(NSDictionary *)attributes
                                       flags:(NSUInteger)flags
                                      report:(void (^)(NSArray *plugIns, NSError *error))report;
- (void)cancel;
@end

@interface PKHost : NSObject
@property (readonly) NSDictionary *activePlugIns;
@property (readonly) NSDictionary *activeOneShots;
+ (instancetype)defaultHost;
- (void)discoverPlugInsForAttributes:(NSDictionary *)attributes
                               flags:(NSUInteger)flags
                               found:(void (^)(NSArray *plugIns, NSError *error))found;
- (id)continuouslyDiscoverPlugInsForAttributes:(NSDictionary *)attributes
                                         flags:(NSUInteger)flags
                                         found:(void (^)(NSArray *plugIns, NSError *error))found;
- (void)cancelPlugInDiscovery:(id)driver;
- (PKHostPlugIn *)findPlugInByUUID:(NSUUID *)uuid;
- (PKHostPlugIn *)findPlugInByPathURL:(NSURL *)url;
- (PKHostPlugIn *)activePlugInForIdentifier:(NSString *)identifier;
- (void)accessPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags with:(void (^)(NSError *error))completion;
- (void)readyPlugIns:(NSArray *)plugIns flags:(NSUInteger)flags with:(void (^)(NSError *error))completion;
- (void)activatePlugIn:(PKHostPlugIn *)plugIn;
- (void)deactivatePlugIn:(PKHostPlugIn *)plugIn;
- (void)setElection:(NSInteger)election forPlugIn:(PKHostPlugIn *)plugIn;
- (void)setExtensionState:(NSDictionary *)state forPlugIn:(PKHostPlugIn *)plugIn;
@end

@interface PKManager : NSObject
+ (instancetype)defaultManager;
- (NSString *)containingAppForPlugInWithPid:(pid_t)pid;
- (NSString *)containingAppForExtensionProperties:(NSDictionary *)properties;
- (NSDictionary *)informationForPlugInWithPid:(pid_t)pid;
- (void)registerPlugInAtURL:(NSURL *)url result:(void (^)(NSError *error))result;
- (void)unregisterPlugInAtURL:(NSURL *)url result:(void (^)(NSError *error))result;
- (void)registerPlugInsInBundle:(NSURL *)url result:(void (^)(NSError *error))result;
- (void)unregisterPlugInsInBundle:(NSURL *)url result:(void (^)(NSError *error))result;
- (void)holdPlugInsInApplication:(NSURL *)url result:(void (^)(id token, NSError *error))result;
- (void)releaseHold:(id)token;
- (void)forceHoldPlugIn:(id<PKPlugIn>)plugIn result:(void (^)(id token, NSError *error))result;
@end

@interface PKSandboxExtension : NSObject
@property (retain) NSString *token;
@property (assign) int64_t handle;
- (instancetype)initWithExtension:(NSString *)token;
- (void)consume;
- (void)expel;
@end

@interface PKService : NSObject
@property (retain) id delegate;
@property (retain) NSDictionary *personalities;
@property (retain) PKServicePersonality *solePersonality;
@property (retain) dispatch_queue_t _sync;
+ (instancetype)defaultService;
+ (void)main;
- (void)run;
- (void)registerPersonality:(PKServicePersonality *)personality;
- (BOOL)unregisterPersonality:(PKServicePersonality *)personality;
@end

@interface PKXPCObject : NSObject <NSSecureCoding>
@property (retain) xpc_object_t object;
+ (instancetype)object:(xpc_object_t)object;
- (instancetype)initWithObject:(xpc_object_t)object;
@end
