#import <AppKit/AppKit.h>
#import <stdio.h>
#import <string.h>

#import "ATAppPatcher.h"

static void ATPrintUsage(const char *prog)
{
    fprintf(stderr,
            "Usage: %s [options] <path/to/App.app>\n"
            "       %s --install-runtime [options]\n"
            "       %s --unpatch <path/to/App.app>\n"
            "\n"
            "Headless in-place patcher for OS X 10.10 apps on OS X 10.9.\n"
            "Installs libOSXFillins*.dylib and proxy shims into /usr/local/lib/osx-on-osx10.9/,\n"
            "backs up Contents/MacOS/<exe> to <exe>.orig and Info.plist to Info.plist.orig,\n"
            "patches LC_VERSION_MIN_MACOSX to 10.9.0 and LSMinimumSystemVersion to 10.9.0,\n"
            "and writes an OS X 10.9-guarded launcher wrapper (no LC_LOAD_DYLIB edits).\n"
            "\n"
            "Options:\n"
            "  --install-runtime        Install runtime dylibs/shims only and exit\n"
            "  --unpatch                Restore original binary and Info.plist from backups\n"
            "  --install-dir <path>     Runtime install root (default: %s)\n"
            "  --lib-dir <path>         Source directory containing libOSXFillins*.dylib\n"
            "  --shims-dir <path>       Source directory containing shims/\n"
            "  --skip-runtime-install   Skip copying runtime dylibs/shims\n"
            "  --no-nested              Skip patching nested helpers, frameworks, and plists\n"
            "  --spoof-os <ver>         Export OSXFILLINS_SPOOF_OS in wrapper\n"
            "  --flat-namespace         Export DYLD_FORCE_FLAT_NAMESPACE=1 in wrapper\n"
            "  --help, -h               Show this message\n",
            prog, prog, prog,
            ATAppPatcherDefaultInstallRoot.UTF8String);
}

static BOOL ATIsSystemLaunchArg(const char *arg)
{
    return (strncmp(arg, "-psn_", 5) == 0 ||
            strcmp(arg, "-NSDocumentRevisionsDebugMode") == 0);
}

@interface ATPatcherAppDelegate : NSObject <NSApplicationDelegate>
@property (nonatomic, strong) ATAppPatcher *patcher;
@end

@implementation ATPatcherAppDelegate

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _patcher = [[ATAppPatcher alloc] init];
    }
    return self;
}

- (ATAppPatchOptions *)makeOptions
{
    ATAppPatchOptions *opts = [ATAppPatchOptions defaultOptions];
    opts.logHandler = ^(NSString *msg) {
        fprintf(stdout, "%s\n", msg.UTF8String);
    };
    return opts;
}

- (BOOL)application:(__unused NSApplication *)sender openFile:(NSString *)filename
{
    NSError *error = nil;
    NSURL *url = [NSURL fileURLWithPath:filename isDirectory:YES];
    ATAppPatchResult *res = [self.patcher patchApplicationAtURL:url options:[self makeOptions] error:&error];
    if (res == nil) {
        fprintf(stderr, "error: %s\n", error.localizedDescription.UTF8String);
        return NO;
    }
    fprintf(stdout, "Patched %s in-place.\n", filename.UTF8String);
    return YES;
}

- (void)application:(__unused NSApplication *)sender openFiles:(NSArray *)filenames
{
    BOOL allOK = YES;
    for (NSString *path in filenames) {
        if (![self application:sender openFile:path]) {
            allOK = NO;
        }
    }
    [sender replyToOpenOrPrint:allOK ? NSApplicationDelegateReplySuccess : NSApplicationDelegateReplyFailure];
}

@end

int main(int argc, const char *argv[])
{
    @autoreleasepool {
        /* Collect non-system CLI arguments. */
        NSMutableArray *cliArgs = [NSMutableArray array];
        for (int i = 1; i < argc; i++) {
            if (ATIsSystemLaunchArg(argv[i])) {
                if (strcmp(argv[i], "-NSDocumentRevisionsDebugMode") == 0 && i + 1 < argc) {
                    i++;
                }
                continue;
            }
            [cliArgs addObject:[NSString stringWithUTF8String:argv[i]]];
        }

        if (cliArgs.count == 0) {
            /* Headless .app mode (no UI, no windows, no menus): handles drag-and-drop openFile:. */
            NSApplication *app = [NSApplication sharedApplication];
            ATPatcherAppDelegate *delegate = [[ATPatcherAppDelegate alloc] init];
            app.delegate = delegate;
            [app run];
            return 0;
        }

        ATAppPatchOptions *opts = [ATAppPatchOptions defaultOptions];
        opts.logHandler = ^(NSString *msg) {
            fprintf(stdout, "%s\n", msg.UTF8String);
        };

        BOOL installRuntimeOnly = NO;
        BOOL unpatch = NO;
        NSMutableArray *positional = [NSMutableArray array];

        for (NSUInteger i = 0; i < cliArgs.count; i++) {
            NSString *arg = cliArgs[i];
            if ([arg isEqualToString:@"--help"] || [arg isEqualToString:@"-h"]) {
                ATPrintUsage(argv[0]);
                return 0;
            } else if ([arg isEqualToString:@"--install-runtime"]) {
                installRuntimeOnly = YES;
            } else if ([arg isEqualToString:@"--unpatch"]) {
                unpatch = YES;
            } else if ([arg isEqualToString:@"--skip-runtime-install"]) {
                opts.skipRuntimeInstall = YES;
            } else if ([arg isEqualToString:@"--no-nested"]) {
                opts.patchNestedItems = NO;
            } else if ([arg isEqualToString:@"--flat-namespace"]) {
                opts.flatNamespace = YES;
            } else if ([arg isEqualToString:@"--install-dir"] && i + 1 < cliArgs.count) {
                opts.installRoot = cliArgs[++i];
            } else if ([arg isEqualToString:@"--lib-dir"] && i + 1 < cliArgs.count) {
                opts.sourceLibDirectory = cliArgs[++i];
            } else if ([arg isEqualToString:@"--shims-dir"] && i + 1 < cliArgs.count) {
                opts.sourceShimsDirectory = cliArgs[++i];
            } else if ([arg isEqualToString:@"--spoof-os"] && i + 1 < cliArgs.count) {
                opts.spoofOSVersion = cliArgs[++i];
            } else if ([arg isEqualToString:@"--"]) {
                for (NSUInteger j = i + 1; j < cliArgs.count; j++) {
                    [positional addObject:cliArgs[j]];
                }
                break;
            } else if ([arg hasPrefix:@"-"]) {
                fprintf(stderr, "Unknown option: %s\n", arg.UTF8String);
                ATPrintUsage(argv[0]);
                return 2;
            } else {
                [positional addObject:arg];
            }
        }

        ATAppPatcher *patcher = [[ATAppPatcher alloc] init];
        NSError *error = nil;

        if (installRuntimeOnly) {
            if (![patcher installRuntimeWithOptions:opts error:&error]) {
                fprintf(stderr, "error: %s\n", error.localizedDescription.UTF8String);
                return 1;
            }
            fprintf(stdout, "Runtime installed to %s\n", opts.installRoot.UTF8String);
            return 0;
        }

        if (positional.count != 1) {
            ATPrintUsage(argv[0]);
            return 2;
        }

        NSString *targetPath = positional[0];
        NSURL *appURL = [NSURL fileURLWithPath:targetPath isDirectory:YES];

        if (unpatch) {
            if (![patcher unpatchApplicationAtURL:appURL error:&error]) {
                fprintf(stderr, "error: %s\n", error.localizedDescription.UTF8String);
                return 1;
            }
            fprintf(stdout, "Restored %s from backups.\n", targetPath.UTF8String);
            return 0;
        }

        ATAppPatchResult *result = [patcher patchApplicationAtURL:appURL options:opts error:&error];
        if (result == nil) {
            fprintf(stderr, "error: %s\n", error.localizedDescription.UTF8String);
            return 1;
        }

        fprintf(stdout, "Patched in-place: %s\n", result.appURL.path.UTF8String);
        fprintf(stdout, "  backup_binary: %s\n", result.originalBinaryBackupURL.path.UTF8String);
        fprintf(stdout, "  real_binary:   %s\n", result.patchedRealBinaryURL.path.UTF8String);
        fprintf(stdout, "  wrapper:       %s\n", result.wrapperURL.path.UTF8String);
        fprintf(stdout, "  backup_plist:  %s\n", result.originalPlistBackupURL.path.UTF8String);
        fprintf(stdout, "  insert_lib:    %s\n", result.insertedLibraryPath.UTF8String);
        fprintf(stdout, "  min_os_patch:  %s\n", result.minOSPatched ? "yes" : "unchanged");
        fprintf(stdout, "  sig_stripped:  %s\n", result.signatureStripped ? "yes" : "already unsigned");
        fprintf(stdout, "  plist_patch:   %s\n", result.plistPatched ? "yes" : "unchanged");
        fprintf(stdout, "  nested_bins:   %lu\n", (unsigned long)result.nestedBinariesPatched);
        fprintf(stdout, "  nested_plists: %lu\n", (unsigned long)result.nestedPlistsPatched);
        for (NSString *warn in result.warnings) {
            fprintf(stderr, "warning: %s\n", warn.UTF8String);
        }
        return 0;
    }
}
