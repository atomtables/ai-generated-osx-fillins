#import <Foundation/Foundation.h>

extern NSString * const ATAppPatcherDefaultInstallRoot;
extern NSString * const ATAppPatcherErrorDomain;

typedef NS_ENUM(NSInteger, ATAppPatcherErrorCode) {
    ATAppPatcherErrorInvalidAppBundle = 1,
    ATAppPatcherErrorMissingExecutable = 2,
    ATAppPatcherErrorRuntimeInstallFailed = 3,
    ATAppPatcherErrorBackupFailed = 4,
    ATAppPatcherErrorMachOPatchFailed = 5,
    ATAppPatcherErrorPlistPatchFailed = 6,
    ATAppPatcherErrorWrapperWriteFailed = 7,
    ATAppPatcherErrorUnpatchFailed = 8,
};

@interface ATAppPatchOptions : NSObject
@property (nonatomic, copy) NSString *installRoot;
@property (nonatomic, copy) NSString *sourceLibDirectory;
@property (nonatomic, copy) NSString *sourceShimsDirectory;
@property (nonatomic, copy) NSString *spoofOSVersion;
@property (nonatomic, assign) BOOL flatNamespace;
@property (nonatomic, assign) BOOL skipRuntimeInstall;
@property (nonatomic, assign) BOOL patchNestedItems;
@property (nonatomic, copy) void (^logHandler)(NSString *message);
+ (instancetype)defaultOptions;
@end

@interface ATAppPatchResult : NSObject
@property (nonatomic, strong) NSURL *appURL;
@property (nonatomic, copy) NSString *executableName;
@property (nonatomic, strong) NSURL *originalBinaryBackupURL;
@property (nonatomic, strong) NSURL *patchedRealBinaryURL;
@property (nonatomic, strong) NSURL *wrapperURL;
@property (nonatomic, strong) NSURL *originalPlistBackupURL;
@property (nonatomic, copy) NSString *installedRuntimeRoot;
@property (nonatomic, copy) NSString *insertedLibraryPath;
@property (nonatomic, assign) BOOL minOSPatched;
@property (nonatomic, assign) BOOL plistPatched;
@property (nonatomic, assign) BOOL signatureStripped;
@property (nonatomic, assign) NSUInteger nestedBinariesPatched;
@property (nonatomic, assign) NSUInteger nestedPlistsPatched;
@property (nonatomic, copy) NSArray *warnings;
@end

@interface ATAppPatcher : NSObject
- (BOOL)installRuntimeWithOptions:(ATAppPatchOptions *)options error:(NSError **)error;
- (ATAppPatchResult *)patchApplicationAtURL:(NSURL *)appURL
                                    options:(ATAppPatchOptions *)options
                                      error:(NSError **)error;
- (BOOL)unpatchApplicationAtURL:(NSURL *)appURL error:(NSError **)error;
- (BOOL)isApplicationPatchedAtURL:(NSURL *)appURL;
@end
