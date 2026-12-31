#import "ATAppPatcher.h"

#import "osxfillins_macho.h"
#import <fcntl.h>
#import <sys/stat.h>
#import <sys/time.h>
#import <unistd.h>

NSString * const ATAppPatcherDefaultInstallRoot = @"/usr/local/lib/osx-on-osx10.9";
NSString * const ATAppPatcherErrorDomain = @"com.atomtables.OSXFillinsPatcher";

static NSError *ATMakeError(ATAppPatcherErrorCode code, NSString *message)
{
    return [NSError errorWithDomain:ATAppPatcherErrorDomain
                               code:code
                           userInfo:@{ NSLocalizedDescriptionKey : message ?: @"Unknown patcher error." }];
}

static NSString *ATShellSingleQuote(NSString *str)
{
    NSString *escaped = [str stringByReplacingOccurrencesOfString:@"'" withString:@"'\\''"];
    return [NSString stringWithFormat:@"'%@'", escaped ?: @""];
}

static BOOL ATRunCommand(NSString *launchPath,
                         NSArray *arguments,
                         NSString **outOutput,
                         int *outStatus,
                         NSError **error)
{
    NSTask *task = [[NSTask alloc] init];
    task.launchPath = launchPath;
    task.arguments = arguments ?: @[];

    NSPipe *pipe = [NSPipe pipe];
    task.standardOutput = pipe;
    task.standardError = pipe;

    @try {
        [task launch];
    } @catch (NSException *ex) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Failed to launch %@: %@", launchPath, ex.reason]);
        }
        return NO;
    }

    NSData *data = [[pipe fileHandleForReading] readDataToEndOfFile];
    [task waitUntilExit];

    if (outOutput != NULL) {
        *outOutput = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] ?: @"";
    }
    if (outStatus != NULL) {
        *outStatus = [task terminationStatus];
    }
    return YES;
}

static void ATRefreshLaunchServicesForAppPath(NSString *appPath,
                                              NSMutableArray *warnings,
                                              ATAppPatchOptions *opts)
{
    if (appPath.length == 0) {
        return;
    }
    /* Touch the bundle root mtime so Finder/LaunchServices notices Info.plist changes. */
    utimes([appPath fileSystemRepresentation], NULL);

    NSString *lsregister = @"/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister";
    if (![[NSFileManager defaultManager] isExecutableFileAtPath:lsregister]) {
        return;
    }

    NSString *out = nil;
    int status = -1;
    NSError *runErr = nil;
    if (!ATRunCommand(lsregister, @[ @"-f", appPath ], &out, &status, &runErr) || status != 0) {
        NSString *msg = [NSString stringWithFormat:@"lsregister -f failed (status %d): %@ %@",
                         status, runErr.localizedDescription ?: @"", out ?: @""];
        if (warnings != nil) {
            [warnings addObject:msg];
        }
        if (opts.logHandler != nil) {
            opts.logHandler([NSString stringWithFormat:@"WARNING: %@", msg]);
        }
    } else if (opts.logHandler != nil) {
        opts.logHandler([NSString stringWithFormat:@"Refreshed LaunchServices registration for %@", appPath]);
    }
}

static NSString *ATBuildEffectiveFrameworkPath(NSString *contentsDir,
                                               NSString *globalFwPath,
                                               NSMutableArray *warnings,
                                               ATAppPatchOptions *opts)
{
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *appFwDir = [contentsDir stringByAppendingPathComponent:@"Frameworks"];
    NSString *localShimsRoot = [contentsDir stringByAppendingPathComponent:@".osxfillins-shims"];
    NSString *localFwDir = [localShimsRoot stringByAppendingPathComponent:@"Frameworks"];

    NSArray *appFws = [fm contentsOfDirectoryAtPath:appFwDir error:NULL];
    NSArray *shimFws = [fm contentsOfDirectoryAtPath:globalFwPath error:NULL];
    if (appFws.count == 0 || shimFws.count == 0) {
        [fm removeItemAtPath:localShimsRoot error:NULL];
        return globalFwPath;
    }

    NSMutableSet *appFwSet = [NSMutableSet set];
    for (NSString *name in appFws) {
        if ([name hasSuffix:@".framework"]) {
            [appFwSet addObject:name];
        }
    }

    NSMutableArray *colliding = [NSMutableArray array];
    for (NSString *name in shimFws) {
        if ([name hasSuffix:@".framework"] && [appFwSet containsObject:name]) {
            [colliding addObject:name];
        }
    }

    if (colliding.count == 0) {
        [fm removeItemAtPath:localShimsRoot error:NULL];
        return globalFwPath;
    }

    [fm removeItemAtPath:localShimsRoot error:NULL];
    NSError *fsErr = nil;
    if (![fm createDirectoryAtPath:localFwDir withIntermediateDirectories:YES attributes:nil error:&fsErr]) {
        NSString *msg = [NSString stringWithFormat:@"Failed to create %@: %@", localFwDir, fsErr.localizedDescription];
        if (warnings != nil) {
            [warnings addObject:msg];
        }
        return globalFwPath;
    }

    NSSet *collidingSet = [NSSet setWithArray:colliding];
    for (NSString *name in shimFws) {
        if (![name hasSuffix:@".framework"] || [collidingSet containsObject:name]) {
            continue;
        }
        NSString *src = [globalFwPath stringByAppendingPathComponent:name];
        NSString *dst = [localFwDir stringByAppendingPathComponent:name];
        if (![fm createSymbolicLinkAtPath:dst withDestinationPath:src error:&fsErr]) {
            NSString *msg = [NSString stringWithFormat:@"Failed to link shim %@ -> %@: %@", dst, src, fsErr.localizedDescription];
            if (warnings != nil) {
                [warnings addObject:msg];
            }
        }
    }

    NSString *listStr = [[colliding sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@", "];
    if (opts.logHandler != nil) {
        opts.logHandler([NSString stringWithFormat:@"Excluded colliding bundled framework shim(s): %@ (using %@)",
                         listStr, localFwDir]);
    }
    return localFwDir;
}

@implementation ATAppPatchOptions

+ (instancetype)defaultOptions
{
    ATAppPatchOptions *opts = [[ATAppPatchOptions alloc] init];
    opts.installRoot = ATAppPatcherDefaultInstallRoot;
    opts.flatNamespace = NO;
    opts.skipRuntimeInstall = NO;
    opts.patchNestedItems = YES;
    return opts;
}

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _installRoot = [ATAppPatcherDefaultInstallRoot copy];
        _patchNestedItems = YES;
    }
    return self;
}

@end

@implementation ATAppPatchResult

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _warnings = @[];
    }
    return self;
}

@end

@implementation ATAppPatcher

- (void)log:(NSString *)message options:(ATAppPatchOptions *)options
{
    if (options.logHandler != nil) {
        options.logHandler(message);
    }
}

- (NSString *)effectiveInstallRootForOptions:(ATAppPatchOptions *)options
{
    if (options.installRoot.length > 0) {
        return [options.installRoot stringByStandardizingPath];
    }
    return ATAppPatcherDefaultInstallRoot;
}

- (NSString *)readExecutableNameFromAppPath:(NSString *)appPath error:(NSError **)error
{
    NSString *plistPath = [appPath stringByAppendingPathComponent:@"Contents/Info.plist"];
    NSData *plistData = [NSData dataWithContentsOfFile:plistPath];
    if (plistData == nil) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorInvalidAppBundle,
                                 [NSString stringWithFormat:@"Missing Contents/Info.plist at %@", appPath]);
        }
        return nil;
    }

    NSError *plistError = nil;
    id plist = [NSPropertyListSerialization propertyListWithData:plistData
                                                         options:NSPropertyListImmutable
                                                          format:NULL
                                                           error:&plistError];
    if (![plist isKindOfClass:[NSDictionary class]]) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorInvalidAppBundle,
                                 [NSString stringWithFormat:@"Failed to parse Info.plist: %@",
                                  plistError.localizedDescription ?: @"invalid format"]);
        }
        return nil;
    }

    NSString *execName = [(NSDictionary *)plist objectForKey:@"CFBundleExecutable"];
    if (![execName isKindOfClass:[NSString class]] || execName.length == 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorMissingExecutable,
                                 @"Info.plist does not define a valid CFBundleExecutable.");
        }
        return nil;
    }
    return execName;
}

- (NSString *)discoverDirectoryWithExplicitPath:(NSString *)explicitPath
                               bundleSubdirName:(NSString *)bundleSubdir
                                    cwdRelative:(NSString *)cwdRel
{
    NSFileManager *fm = [NSFileManager defaultManager];
    BOOL isDir = NO;
    if (explicitPath.length > 0) {
        NSString *std = [explicitPath stringByStandardizingPath];
        if ([fm fileExistsAtPath:std isDirectory:&isDir] && isDir) {
            return std;
        }
        return nil;
    }

    NSString *resPath = [[NSBundle mainBundle] resourcePath];
    if (resPath.length > 0) {
        NSString *cand = [resPath stringByAppendingPathComponent:bundleSubdir];
        if ([fm fileExistsAtPath:cand isDirectory:&isDir] && isDir) {
            return cand;
        }
    }

    NSString *cwd = [fm currentDirectoryPath];
    if (cwd.length > 0) {
        NSString *cand = [cwd stringByAppendingPathComponent:cwdRel];
        if ([fm fileExistsAtPath:cand isDirectory:&isDir] && isDir) {
            return cand;
        }
    }
    return nil;
}

- (BOOL)installRuntimeWithOptions:(ATAppPatchOptions *)options error:(NSError **)error
{
    ATAppPatchOptions *opts = options ?: [ATAppPatchOptions defaultOptions];
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *installRoot = [self effectiveInstallRootForOptions:opts];
    NSString *destLibDir = [installRoot stringByAppendingPathComponent:@"lib"];
    NSString *destShimsDir = [installRoot stringByAppendingPathComponent:@"shims"];
    NSString *destUmbrella = [destLibDir stringByAppendingPathComponent:@"libOSXFillins.dylib"];
    NSString *destFrameworks = [destShimsDir stringByAppendingPathComponent:@"Frameworks"];

    NSString *srcLibDir = [self discoverDirectoryWithExplicitPath:opts.sourceLibDirectory
                                                 bundleSubdirName:@"lib"
                                                      cwdRelative:@"build/lib"];
    NSString *srcShimsDir = [self discoverDirectoryWithExplicitPath:opts.sourceShimsDirectory
                                                   bundleSubdirName:@"shims"
                                                        cwdRelative:@"shims"];

    if (opts.sourceLibDirectory.length > 0 && srcLibDir == nil) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Source lib directory not found: %@", opts.sourceLibDirectory]);
        }
        return NO;
    }
    if (opts.sourceShimsDirectory.length > 0 && srcShimsDir == nil) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Source shims directory not found: %@", opts.sourceShimsDirectory]);
        }
        return NO;
    }

    BOOL alreadyInstalled = ([fm isReadableFileAtPath:destUmbrella] &&
                             [fm fileExistsAtPath:destFrameworks]);
    if ((srcLibDir == nil || srcShimsDir == nil) && alreadyInstalled) {
        [self log:[NSString stringWithFormat:@"Using already-installed runtime at %@", installRoot] options:opts];
        return YES;
    }
    if (srcLibDir == nil || srcShimsDir == nil) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:
                                  @"Could not locate source libOSXFillins*.dylib or shims directories, and %@ is not yet installed. Pass --lib-dir and --shims-dir.",
                                  installRoot]);
        }
        return NO;
    }

    NSError *fsError = nil;
    if (![fm createDirectoryAtPath:destLibDir withIntermediateDirectories:YES attributes:nil error:&fsError]) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Failed to create %@: %@",
                                  destLibDir, fsError.localizedDescription]);
        }
        return NO;
    }

    /* Copy libOSXFillins*.dylib into <installRoot>/lib/ */
    NSArray *libEntries = [fm contentsOfDirectoryAtPath:srcLibDir error:&fsError];
    if (libEntries == nil) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Failed to list %@: %@",
                                  srcLibDir, fsError.localizedDescription]);
        }
        return NO;
    }

    NSUInteger copiedLibs = 0;
    for (NSString *name in libEntries) {
        if (![name hasPrefix:@"libOSXFillins"] || ![name hasSuffix:@".dylib"]) {
            continue;
        }
        NSString *srcFile = [srcLibDir stringByAppendingPathComponent:name];
        NSString *dstFile = [destLibDir stringByAppendingPathComponent:name];
        if ([fm fileExistsAtPath:dstFile]) {
            [fm removeItemAtPath:dstFile error:NULL];
        }
        if (![fm copyItemAtPath:srcFile toPath:dstFile error:&fsError]) {
            if (error != NULL) {
                *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                     [NSString stringWithFormat:@"Failed to copy %@ -> %@: %@",
                                      srcFile, dstFile, fsError.localizedDescription]);
            }
            return NO;
        }
        copiedLibs++;
    }

    if (copiedLibs == 0 || ![fm isReadableFileAtPath:destUmbrella]) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"libOSXFillins.dylib not found after copying from %@", srcLibDir]);
        }
        return NO;
    }

    /* Mirror shims/ into <installRoot>/shims/ preserving symlinks */
    if ([fm fileExistsAtPath:destShimsDir]) {
        if (![fm removeItemAtPath:destShimsDir error:&fsError]) {
            if (error != NULL) {
                *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                     [NSString stringWithFormat:@"Failed to replace %@: %@",
                                      destShimsDir, fsError.localizedDescription]);
            }
            return NO;
        }
    }

    NSString *cpOut = nil;
    int cpStatus = -1;
    NSError *cpErr = nil;
    if (!ATRunCommand(@"/bin/cp", @[ @"-Rp", srcShimsDir, destShimsDir ], &cpOut, &cpStatus, &cpErr) || cpStatus != 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Failed to copy shims %@ -> %@ (status %d): %@ %@",
                                  srcShimsDir, destShimsDir, cpStatus,
                                  cpErr.localizedDescription ?: @"", cpOut ?: @""]);
        }
        return NO;
    }

    /* Rewrite <installRoot>/shims/lib/libOSXFillins*.dylib symlinks to ../../lib/<name> */
    NSString *destShimLibDir = [destShimsDir stringByAppendingPathComponent:@"lib"];
    NSArray *shimLibEntries = [fm contentsOfDirectoryAtPath:destShimLibDir error:&fsError];
    if (shimLibEntries != nil) {
        for (NSString *name in shimLibEntries) {
            if (![name hasPrefix:@"libOSXFillins"] || ![name hasSuffix:@".dylib"]) {
                continue;
            }
            NSString *linkPath = [destShimLibDir stringByAppendingPathComponent:name];
            NSString *relTarget = [@"../../lib" stringByAppendingPathComponent:name];
            [fm removeItemAtPath:linkPath error:NULL];
            if (![fm createSymbolicLinkAtPath:linkPath withDestinationPath:relTarget error:&fsError]) {
                if (error != NULL) {
                    *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                         [NSString stringWithFormat:@"Failed to relink %@ -> %@: %@",
                                          linkPath, relTarget, fsError.localizedDescription]);
                }
                return NO;
            }
        }
    }

    if (![fm isReadableFileAtPath:destUmbrella] || ![fm fileExistsAtPath:destFrameworks]) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Runtime verification failed under %@", installRoot]);
        }
        return NO;
    }

    [self log:[NSString stringWithFormat:@"Installed %lu dylibs and proxy shims into %@",
               (unsigned long)copiedLibs, installRoot] options:opts];
    return YES;
}

- (ATAppPatchResult *)patchApplicationAtURL:(NSURL *)appURL
                                    options:(ATAppPatchOptions *)options
                                      error:(NSError **)error
{
    ATAppPatchOptions *opts = options ?: [ATAppPatchOptions defaultOptions];
    NSFileManager *fm = [NSFileManager defaultManager];

    if (appURL == nil) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorInvalidAppBundle, @"Application URL is nil.");
        }
        return nil;
    }

    NSString *appPath = [[appURL path] stringByStandardizingPath];
    BOOL isDir = NO;
    if (![fm fileExistsAtPath:appPath isDirectory:&isDir] || !isDir) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorInvalidAppBundle,
                                 [NSString stringWithFormat:@"Not an .app bundle directory: %@", appPath]);
        }
        return nil;
    }

    NSString *execName = [self readExecutableNameFromAppPath:appPath error:error];
    if (execName == nil) {
        return nil;
    }

    if (!opts.skipRuntimeInstall) {
        if (![self installRuntimeWithOptions:opts error:error]) {
            return nil;
        }
    }

    NSString *installRoot = [self effectiveInstallRootForOptions:opts];
    NSString *insertedLibraryPath = [[installRoot stringByAppendingPathComponent:@"lib"]
                                     stringByAppendingPathComponent:@"libOSXFillins.dylib"];
    if (![fm isReadableFileAtPath:insertedLibraryPath]) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorRuntimeInstallFailed,
                                 [NSString stringWithFormat:@"Missing runtime library at %@", insertedLibraryPath]);
        }
        return nil;
    }

    NSString *contentsDir = [appPath stringByAppendingPathComponent:@"Contents"];
    NSString *macOSDir = [contentsDir stringByAppendingPathComponent:@"MacOS"];
    NSString *plistPath = [contentsDir stringByAppendingPathComponent:@"Info.plist"];
    NSString *plistOrigPath = [contentsDir stringByAppendingPathComponent:@"Info.plist.orig"];
    NSString *execPath = [macOSDir stringByAppendingPathComponent:execName];
    NSString *origBackupPath = [macOSDir stringByAppendingPathComponent:[execName stringByAppendingString:@".orig"]];
    NSString *realPath = [macOSDir stringByAppendingPathComponent:[execName stringByAppendingString:@".real"]];
    NSString *codeSigDir = [contentsDir stringByAppendingPathComponent:@"_CodeSignature"];

    char errBuf[256] = { 0 };
    NSMutableArray *warnings = [NSMutableArray array];

    /* 1. Preserve untouched backups (idempotent). */
    if (![fm fileExistsAtPath:origBackupPath]) {
        ATXMachOInfo preCheck;
        if (ATXInspectMachO([execPath fileSystemRepresentation], &preCheck, errBuf, sizeof(errBuf)) != 0 ||
            !preCheck.isValidMachO) {
            if (error != NULL) {
                *error = ATMakeError(ATAppPatcherErrorBackupFailed,
                                     [NSString stringWithFormat:
                                      @"Executable at %@ is not a valid 64-bit Mach-O binary (%s) and no .orig backup exists.",
                                      execPath, errBuf]);
            }
            return nil;
        }
        if (ATXCopyFile([execPath fileSystemRepresentation], [origBackupPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
            if (error != NULL) {
                *error = ATMakeError(ATAppPatcherErrorBackupFailed,
                                     [NSString stringWithFormat:@"Failed to back up original binary: %s", errBuf]);
            }
            return nil;
        }
        chmod([origBackupPath fileSystemRepresentation], 0755);
        [self log:[NSString stringWithFormat:@"Backed up original binary to %@", origBackupPath] options:opts];
    }

    if (![fm fileExistsAtPath:plistOrigPath]) {
        if (ATXCopyFile([plistPath fileSystemRepresentation], [plistOrigPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
            if (error != NULL) {
                *error = ATMakeError(ATAppPatcherErrorBackupFailed,
                                     [NSString stringWithFormat:@"Failed to back up Info.plist: %s", errBuf]);
            }
            return nil;
        }
        [self log:[NSString stringWithFormat:@"Backed up original Info.plist to %@", plistOrigPath] options:opts];
    }

    /* 2. Inspect untouched original binary. */
    ATXMachOInfo origInfo;
    if (ATXInspectMachO([origBackupPath fileSystemRepresentation], &origInfo, errBuf, sizeof(errBuf)) != 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorMachOPatchFailed,
                                 [NSString stringWithFormat:@"Failed to inspect backup binary %@: %s", origBackupPath, errBuf]);
        }
        return nil;
    }
    if (origInfo.hasRestrictSection) {
        NSString *warn = @"Binary contains __RESTRICT,__restrict; OS X 10.9 dyld will ignore DYLD_* variables.";
        [warnings addObject:warn];
        [self log:[NSString stringWithFormat:@"WARNING: %@", warn] options:opts];
    }

    /* 3. Create working copy <exec>.orig -> <exec>.real on a fresh inode
     *    (avoids stale XNU ubc_cs_blob caching on previously executed signed binaries). */
    unlink([realPath fileSystemRepresentation]);
    if (ATXCopyFile([origBackupPath fileSystemRepresentation], [realPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorMachOPatchFailed,
                                 [NSString stringWithFormat:@"Failed to create working binary %@: %s", realPath, errBuf]);
        }
        return nil;
    }
    chmod([realPath fileSystemRepresentation], 0755);

    /* 4. Patch 4-byte LC_VERSION_MIN_MACOSX header in-place on <exec>.real. */
    bool invalidatedSig = false;
    int minRc = ATXPatchMinOSVersion([realPath fileSystemRepresentation], 10, 9, 0, &invalidatedSig, errBuf, sizeof(errBuf));
    if (minRc < 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorMachOPatchFailed,
                                 [NSString stringWithFormat:@"Failed to patch LC_VERSION_MIN_MACOSX: %s", errBuf]);
        }
        return nil;
    }
    BOOL minOSPatched = (minRc > 0);
    [self log:[NSString stringWithFormat:@"LC_VERSION_MIN_MACOSX on %@: %@",
               realPath.lastPathComponent, minOSPatched ? @"patched -> 10.9.0" : @"already <= 10.9.0"] options:opts];

    /* 4b. Strip embedded LC_CODE_SIGNATURE from <exec>.real (prevents EXC_CRASH Code Signature Invalid). */
    int sigRc = ATXStripCodeSignature([realPath fileSystemRepresentation], errBuf, sizeof(errBuf));
    if (sigRc < 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorMachOPatchFailed,
                                 [NSString stringWithFormat:@"Failed to strip LC_CODE_SIGNATURE: %s", errBuf]);
        }
        return nil;
    }
    BOOL signatureStripped = (sigRc > 0);
    [self log:[NSString stringWithFormat:@"LC_CODE_SIGNATURE on %@: %@",
               realPath.lastPathComponent, signatureStripped ? @"stripped" : @"not present"] options:opts];

    /* 5. Patch Contents/Info.plist in-place from pristine Info.plist.orig. */
    if (ATXCopyFile([plistOrigPath fileSystemRepresentation], [plistPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorPlistPatchFailed,
                                 [NSString stringWithFormat:@"Failed to reset Info.plist from backup: %s", errBuf]);
        }
        return nil;
    }
    int plistRc = ATXPatchInfoPlistMinOS([plistPath fileSystemRepresentation], "10.9.0", errBuf, sizeof(errBuf));
    if (plistRc < 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorPlistPatchFailed,
                                 [NSString stringWithFormat:@"Failed to patch Info.plist: %s", errBuf]);
        }
        return nil;
    }
    BOOL plistPatched = (plistRc > 0);
    [self log:[NSString stringWithFormat:@"Info.plist LSMinimumSystemVersion: %@",
               plistPatched ? @"patched -> 10.9.0" : @"unchanged"] options:opts];

    /* 6. Remove stale Contents/_CodeSignature. */
    if ([fm fileExistsAtPath:codeSigDir]) {
        NSError *rmErr = nil;
        if (![fm removeItemAtPath:codeSigDir error:&rmErr]) {
            [warnings addObject:[NSString stringWithFormat:@"Could not remove _CodeSignature: %@", rmErr.localizedDescription]];
        }
    }

    /* 6b. Recursively patch nested Mach-O helpers/frameworks/dylibs, plists, and _CodeSignature dirs. */
    BOOL needsLibCpp = (origInfo.needsLibCppShim || origInfo.isSwiftBinary);
    NSUInteger nestedBinariesPatched = 0;
    NSUInteger nestedPlistsPatched = 0;
    if (opts.patchNestedItems) {
        NSURL *contentsURL = [NSURL fileURLWithPath:contentsDir isDirectory:YES];
        NSArray *keys = @[ NSURLIsSymbolicLinkKey, NSURLIsDirectoryKey, NSURLIsRegularFileKey ];
        NSDirectoryEnumerator *enumerator = [fm enumeratorAtURL:contentsURL
                                     includingPropertiesForKeys:keys
                                                        options:0
                                                   errorHandler:nil];
        NSMutableArray *codeSigDirsToRemove = [NSMutableArray array];
        NSSet *mainPaths = [NSSet setWithObjects:execPath, origBackupPath, realPath, plistPath, plistOrigPath, nil];

        for (NSURL *itemURL in enumerator) {
            NSNumber *isSymlink = nil;
            [itemURL getResourceValue:&isSymlink forKey:NSURLIsSymbolicLinkKey error:nil];
            NSNumber *isDirNum = nil;
            [itemURL getResourceValue:&isDirNum forKey:NSURLIsDirectoryKey error:nil];
            if (isSymlink.boolValue) {
                /* Only skip descendants for directory symlinks; calling skipDescendants
                 * on a file symlink skips the remaining siblings of its parent directory. */
                if (isDirNum.boolValue) {
                    [enumerator skipDescendants];
                }
                continue;
            }

            NSString *itemPath = [[itemURL path] stringByStandardizingPath];
            if ([mainPaths containsObject:itemPath]) {
                continue;
            }
            if ([itemPath hasSuffix:@".orig"] || [itemPath hasSuffix:@".real"]) {
                continue;
            }

            if (isDirNum.boolValue) {
                if ([itemURL.lastPathComponent isEqualToString:@"_CodeSignature"]) {
                    [codeSigDirsToRemove addObject:itemPath];
                    [enumerator skipDescendants];
                }
                continue;
            }

            NSNumber *isRegNum = nil;
            [itemURL getResourceValue:&isRegNum forKey:NSURLIsRegularFileKey error:nil];
            if (!isRegNum.boolValue) {
                continue;
            }

            /* Nested Info.plist files */
            if ([itemURL.lastPathComponent isEqualToString:@"Info.plist"]) {
                NSString *nestedOrig = [itemPath stringByAppendingString:@".orig"];
                BOOL hadOrig = [fm fileExistsAtPath:nestedOrig];
                if (hadOrig) {
                    ATXCopyFile([nestedOrig fileSystemRepresentation], [itemPath fileSystemRepresentation], errBuf, sizeof(errBuf));
                } else {
                    if (ATXCopyFile([itemPath fileSystemRepresentation], [nestedOrig fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
                        [warnings addObject:[NSString stringWithFormat:@"Could not back up nested plist %@: %s", itemPath, errBuf]];
                        continue;
                    }
                }
                int npr = ATXPatchInfoPlistMinOS([itemPath fileSystemRepresentation], "10.9.0", errBuf, sizeof(errBuf));
                if (npr < 0) {
                    if (!hadOrig) {
                        [fm removeItemAtPath:nestedOrig error:NULL];
                    }
                    [warnings addObject:[NSString stringWithFormat:@"Failed to patch nested plist %@: %s", itemPath, errBuf]];
                } else if (npr == 0 && !hadOrig) {
                    [fm removeItemAtPath:nestedOrig error:NULL];
                } else if (npr > 0) {
                    nestedPlistsPatched++;
                    [self log:[NSString stringWithFormat:@"Patched nested Info.plist: %@", itemPath] options:opts];
                }
                continue;
            }

            /* Fast-check Mach-O magic before full inspection. */
            const char *cItemPath = [itemPath fileSystemRepresentation];
            int mfd = open(cItemPath, O_RDONLY);
            if (mfd < 0) {
                continue;
            }
            uint32_t magic = 0;
            ssize_t rbytes = pread(mfd, &magic, sizeof(magic), 0);
            close(mfd);
            if (rbytes != (ssize_t)sizeof(magic) ||
                (magic != 0xfeedfacfU && magic != 0xcafebabeU && magic != 0xbebafecaU)) {
                continue;
            }

            NSString *nestedBackupPath = [itemPath stringByAppendingString:@".orig"];
            BOOL hadBackup = [fm fileExistsAtPath:nestedBackupPath];
            const char *inspectPath = hadBackup ? [nestedBackupPath fileSystemRepresentation] : cItemPath;

            ATXMachOInfo nestedInfo;
            if (ATXInspectMachO(inspectPath, &nestedInfo, errBuf, sizeof(errBuf)) != 0 || !nestedInfo.isValidMachO) {
                continue;
            }
            if (nestedInfo.needsLibCppShim || nestedInfo.isSwiftBinary) {
                needsLibCpp = YES;
            }
            if (nestedInfo.hasRestrictSection) {
                [warnings addObject:[NSString stringWithFormat:@"Nested binary contains __RESTRICT,__restrict: %@", itemPath]];
            }

            BOOL needsMinPatch = (nestedInfo.hasMinOS &&
                                  (nestedInfo.minOS.major > 10 ||
                                   (nestedInfo.minOS.major == 10 && nestedInfo.minOS.minor > 9)));
            if (!needsMinPatch && !nestedInfo.hasCodeSignature) {
                continue;
            }

            struct stat nst;
            mode_t origMode = 0755;
            if (stat(inspectPath, &nst) == 0) {
                origMode = (mode_t)(nst.st_mode & 0777);
            }

            /* Always unlink before writing so XNU drops any cached ubc_cs_blob on the old inode. */
            if (!hadBackup) {
                if (ATXCopyFile(cItemPath, [nestedBackupPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
                    [warnings addObject:[NSString stringWithFormat:@"Could not back up nested binary %@: %s", itemPath, errBuf]];
                    continue;
                }
                chmod([nestedBackupPath fileSystemRepresentation], origMode);
            }
            unlink(cItemPath);
            if (ATXCopyFile([nestedBackupPath fileSystemRepresentation], cItemPath, errBuf, sizeof(errBuf)) != 0) {
                [warnings addObject:[NSString stringWithFormat:@"Could not recreate nested binary %@ from backup: %s", itemPath, errBuf]];
                continue;
            }
            chmod(cItemPath, origMode | 0200);

            int nmr = ATXPatchMinOSVersion(cItemPath, 10, 9, 0, &invalidatedSig, errBuf, sizeof(errBuf));
            if (nmr < 0) {
                [warnings addObject:[NSString stringWithFormat:@"Failed to patch min OS on nested binary %@: %s", itemPath, errBuf]];
                chmod(cItemPath, origMode);
                continue;
            }
            int nsr = ATXStripCodeSignature(cItemPath, errBuf, sizeof(errBuf));
            if (nsr < 0) {
                [warnings addObject:[NSString stringWithFormat:@"Failed to strip signature on nested binary %@: %s", itemPath, errBuf]];
                chmod(cItemPath, origMode);
                continue;
            }
            chmod(cItemPath, origMode);
            nestedBinariesPatched++;
            [self log:[NSString stringWithFormat:@"Patched nested Mach-O (minOS=%s, sig=%s): %@",
                       nmr > 0 ? "10.9" : "kept", nsr > 0 ? "stripped" : "kept", itemPath] options:opts];
        }

        for (NSString *csDir in codeSigDirsToRemove) {
            NSError *rmErr = nil;
            if (![fm removeItemAtPath:csDir error:&rmErr]) {
                [warnings addObject:[NSString stringWithFormat:@"Could not remove nested _CodeSignature %@: %@", csDir, rmErr.localizedDescription]];
            }
        }
    }

    /* 7. Write OS X 10.9-guarded in-place launcher wrapper (no LC_LOAD_DYLIB modification). */
    NSString *shimsDir = [installRoot stringByAppendingPathComponent:@"shims"];
    NSString *globalFwPath = [shimsDir stringByAppendingPathComponent:@"Frameworks"];
    NSString *fwPath = ATBuildEffectiveFrameworkPath(contentsDir, globalFwPath, warnings, opts);
    NSString *shimLibSubdir = needsLibCpp ? @"lib" : @"lib-no-cxx";
    NSString *shimLibPath = [shimsDir stringByAppendingPathComponent:shimLibSubdir];
    if (![fm fileExistsAtPath:shimLibPath]) {
        shimLibPath = [shimsDir stringByAppendingPathComponent:@"lib"];
    }
    NSString *libDir = [installRoot stringByAppendingPathComponent:@"lib"];
    NSString *dyldLibPath = [NSString stringWithFormat:@"%@:%@", shimLibPath, libDir];

    NSMutableString *wrapper = [NSMutableString string];
    [wrapper appendString:@"#!/bin/sh\n"];
    [wrapper appendString:@"SELF_DIR=$(dirname \"$0\")\n"];
    [wrapper appendString:@"OS_VER=$(/usr/bin/sw_vers -productVersion 2>/dev/null)\n"];
    [wrapper appendString:@"case \"$OS_VER\" in\n"];
    [wrapper appendString:@"    10.9|10.9.*)\n"];
    [wrapper appendFormat:@"        if [ -r %@ ]; then\n", ATShellSingleQuote(insertedLibraryPath)];
    [wrapper appendString:@"            unset DYLD_FORCE_FLAT_NAMESPACE DYLD_INSERT_LIBRARIES\n"];
    [wrapper appendFormat:@"            export DYLD_FRAMEWORK_PATH=%@\n", ATShellSingleQuote(fwPath)];
    [wrapper appendFormat:@"            export DYLD_LIBRARY_PATH=%@\n", ATShellSingleQuote(dyldLibPath)];
    [wrapper appendFormat:@"            export DYLD_INSERT_LIBRARIES=%@\n", ATShellSingleQuote(insertedLibraryPath)];
    if (opts.flatNamespace) {
        [wrapper appendString:@"            export DYLD_FORCE_FLAT_NAMESPACE=1\n"];
    }
    if (opts.spoofOSVersion.length > 0) {
        [wrapper appendFormat:@"            export OSXFILLINS_SPOOF_OS=%@\n", ATShellSingleQuote(opts.spoofOSVersion)];
    }
    [wrapper appendString:@"        fi\n"];
    [wrapper appendString:@"        ;;\n"];
    [wrapper appendString:@"esac\n"];
    [wrapper appendFormat:@"exec \"$SELF_DIR/%@.real\" \"$@\"\n", execName];

    NSError *writeErr = nil;
    if (![wrapper writeToFile:execPath atomically:YES encoding:NSUTF8StringEncoding error:&writeErr]) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorWrapperWriteFailed,
                                 [NSString stringWithFormat:@"Failed to write launcher wrapper %@: %@",
                                  execPath, writeErr.localizedDescription]);
        }
        return nil;
    }
    chmod([execPath fileSystemRepresentation], 0755);
    [self log:[NSString stringWithFormat:@"Wrote OS X 10.9-guarded launcher wrapper at %@", execPath] options:opts];

    /* 8. Refresh LaunchServices so Finder stops displaying stale LSMinimumSystemVersion dialogs. */
    ATRefreshLaunchServicesForAppPath(appPath, warnings, opts);

    ATAppPatchResult *result = [[ATAppPatchResult alloc] init];
    result.appURL = [NSURL fileURLWithPath:appPath isDirectory:YES];
    result.executableName = execName;
    result.originalBinaryBackupURL = [NSURL fileURLWithPath:origBackupPath];
    result.patchedRealBinaryURL = [NSURL fileURLWithPath:realPath];
    result.wrapperURL = [NSURL fileURLWithPath:execPath];
    result.originalPlistBackupURL = [NSURL fileURLWithPath:plistOrigPath];
    result.installedRuntimeRoot = installRoot;
    result.insertedLibraryPath = insertedLibraryPath;
    result.minOSPatched = minOSPatched;
    result.plistPatched = plistPatched;
    result.signatureStripped = signatureStripped;
    result.nestedBinariesPatched = nestedBinariesPatched;
    result.nestedPlistsPatched = nestedPlistsPatched;
    result.warnings = warnings;
    return result;
}

- (BOOL)unpatchApplicationAtURL:(NSURL *)appURL error:(NSError **)error
{
    NSFileManager *fm = [NSFileManager defaultManager];
    if (appURL == nil) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorUnpatchFailed, @"Application URL is nil.");
        }
        return NO;
    }

    NSString *appPath = [[appURL path] stringByStandardizingPath];
    NSString *execName = [self readExecutableNameFromAppPath:appPath error:error];
    if (execName == nil) {
        return NO;
    }

    NSString *contentsDir = [appPath stringByAppendingPathComponent:@"Contents"];
    NSString *macOSDir = [contentsDir stringByAppendingPathComponent:@"MacOS"];
    NSString *plistPath = [contentsDir stringByAppendingPathComponent:@"Info.plist"];
    NSString *plistOrigPath = [contentsDir stringByAppendingPathComponent:@"Info.plist.orig"];
    NSString *execPath = [macOSDir stringByAppendingPathComponent:execName];
    NSString *origBackupPath = [macOSDir stringByAppendingPathComponent:[execName stringByAppendingString:@".orig"]];
    NSString *realPath = [macOSDir stringByAppendingPathComponent:[execName stringByAppendingString:@".real"]];

    if (![fm fileExistsAtPath:origBackupPath]) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorUnpatchFailed,
                                 [NSString stringWithFormat:@"No original backup found at %@", origBackupPath]);
        }
        return NO;
    }

    char errBuf[256] = { 0 };
    if (ATXCopyFile([origBackupPath fileSystemRepresentation], [execPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
        if (error != NULL) {
            *error = ATMakeError(ATAppPatcherErrorUnpatchFailed,
                                 [NSString stringWithFormat:@"Failed to restore original binary: %s", errBuf]);
        }
        return NO;
    }
    chmod([execPath fileSystemRepresentation], 0755);
    [fm removeItemAtPath:realPath error:NULL];
    [fm removeItemAtPath:origBackupPath error:NULL];

    if ([fm fileExistsAtPath:plistOrigPath]) {
        if (ATXCopyFile([plistOrigPath fileSystemRepresentation], [plistPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
            if (error != NULL) {
                *error = ATMakeError(ATAppPatcherErrorUnpatchFailed,
                                     [NSString stringWithFormat:@"Failed to restore Info.plist: %s", errBuf]);
            }
            return NO;
        }
        [fm removeItemAtPath:plistOrigPath error:NULL];
    }

    /* Restore any nested *.orig backups inside Contents/. */
    NSURL *contentsURL = [NSURL fileURLWithPath:contentsDir isDirectory:YES];
    NSDirectoryEnumerator *enumerator = [fm enumeratorAtURL:contentsURL
                                 includingPropertiesForKeys:@[ NSURLIsSymbolicLinkKey, NSURLIsRegularFileKey ]
                                                    options:0
                                               errorHandler:nil];
    NSMutableArray *nestedOrigs = [NSMutableArray array];
    for (NSURL *itemURL in enumerator) {
        NSNumber *isSymlink = nil;
        [itemURL getResourceValue:&isSymlink forKey:NSURLIsSymbolicLinkKey error:nil];
        NSNumber *isDirNum = nil;
        [itemURL getResourceValue:&isDirNum forKey:NSURLIsDirectoryKey error:nil];
        if (isSymlink.boolValue) {
            if (isDirNum.boolValue) {
                [enumerator skipDescendants];
            }
            continue;
        }
        NSString *itemPath = [[itemURL path] stringByStandardizingPath];
        if ([itemPath hasSuffix:@".orig"]) {
            [nestedOrigs addObject:itemPath];
        }
    }
    for (NSString *bakPath in nestedOrigs) {
        NSString *destPath = [bakPath substringToIndex:(bakPath.length - 5)];
        struct stat bst;
        mode_t mode = 0644;
        if (stat([bakPath fileSystemRepresentation], &bst) == 0) {
            mode = (mode_t)(bst.st_mode & 0777);
        }
        if (ATXCopyFile([bakPath fileSystemRepresentation], [destPath fileSystemRepresentation], errBuf, sizeof(errBuf)) != 0) {
            if (error != NULL) {
                *error = ATMakeError(ATAppPatcherErrorUnpatchFailed,
                                     [NSString stringWithFormat:@"Failed to restore nested backup %@: %s", bakPath, errBuf]);
            }
            return NO;
        }
        chmod([destPath fileSystemRepresentation], mode);
        [fm removeItemAtPath:bakPath error:NULL];
    }

    NSString *localShimsRoot = [contentsDir stringByAppendingPathComponent:@".osxfillins-shims"];
    if ([fm fileExistsAtPath:localShimsRoot]) {
        [fm removeItemAtPath:localShimsRoot error:NULL];
    }

    ATRefreshLaunchServicesForAppPath(appPath, nil, nil);

    return YES;
}

- (BOOL)isApplicationPatchedAtURL:(NSURL *)appURL
{
    if (appURL == nil) {
        return NO;
    }
    NSString *appPath = [[appURL path] stringByStandardizingPath];
    NSString *execName = [self readExecutableNameFromAppPath:appPath error:NULL];
    if (execName == nil) {
        return NO;
    }
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *macOSDir = [[appPath stringByAppendingPathComponent:@"Contents"] stringByAppendingPathComponent:@"MacOS"];
    NSString *origBackupPath = [macOSDir stringByAppendingPathComponent:[execName stringByAppendingString:@".orig"]];
    NSString *realPath = [macOSDir stringByAppendingPathComponent:[execName stringByAppendingString:@".real"]];
    return ([fm fileExistsAtPath:origBackupPath] && [fm fileExistsAtPath:realPath]);
}

@end
