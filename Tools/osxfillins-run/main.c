#include "osxfillins_macho.h"

#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

extern char **environ;

static void ATXPrintUsage(const char *prog)
{
    fprintf(stderr,
            "Usage: %s [options] <app-or-macho> [args...]\n"
            "\n"
            "Options:\n"
            "  --inspect              Print Mach-O compatibility report and exit\n"
            "  --dry-run              Print computed DYLD_* environment and exit\n"
            "  --shims-dir <path>     Directory containing OSXFillins proxy shims\n"
            "  --lib-dir <path>       Directory containing libOSXFillins*.dylib\n"
            "  --patch-min-os         Lower LC_VERSION_MIN_MACOSX to 10.9.0\n"
            "  --in-place             Apply --patch-min-os directly to the binary\n"
            "  --spoof-os <ver>       Set OSXFILLINS_SPOOF_OS (e.g. 10.10.0)\n"
            "  --flat-namespace       Set DYLD_FORCE_FLAT_NAMESPACE=1 (fallback only)\n"
            "  --help                 Show this message\n",
            prog);
}

static void ATXPrintReport(const ATXMachOInfo *info)
{
    printf("executable: %s\n", info->executablePath);
    printf("format: %s%s\n",
           info->isFat ? "fat-macho-64" : "macho-64",
           info->hasX86_64 ? " (x86_64)" : " (non-x86_64)");
    if (info->hasMinOS) {
        printf("min_os: %u.%u.%u\n",
               info->minOS.major, info->minOS.minor, info->minOS.patch);
        printf("sdk_version: %u.%u.%u\n",
               info->sdkVersion.major, info->sdkVersion.minor, info->sdkVersion.patch);
    } else {
        printf("min_os: unknown\n");
    }
    printf("swift_binary: %s\n", info->isSwiftBinary ? "yes" : "no");
    printf("has_frameworks_rpath: %s\n", info->hasSwiftRpath ? "yes" : "no");
    printf("has_restrict_section: %s\n", info->hasRestrictSection ? "yes" : "no");
    printf("has_code_signature: %s\n", info->hasCodeSignature ? "yes" : "no");
    printf("dylib_count: %zu\n", info->dylibCount);
    printf("missing_1010_symbol_count: %zu\n", info->missingSymbolCount);
    for (size_t i = 0; i < info->missingSymbolCount; i++) {
        printf("  missing_1010_symbol: %s\n", info->missing1010Symbols[i]);
    }
    if (info->hasRestrictSection) {
        fprintf(stderr,
                "warning: __RESTRICT,__restrict section detected; OS X 10.9 dyld will ignore DYLD_* variables.\n");
    }
    if (info->isSwiftBinary && !info->hasSwiftRpath) {
        fprintf(stderr,
                "warning: Swift binary lacks a Frameworks LC_RPATH entry (@executable_path/../Frameworks).\n");
    }
}

static char *ATXMakeEnvEntry(const char *key, const char *val)
{
    size_t len = strlen(key) + 1 + strlen(val) + 1;
    char *entry = (char *)malloc(len);
    if (entry != NULL) {
        snprintf(entry, len, "%s=%s", key, val);
    }
    return entry;
}

int main(int argc, char *argv[])
{
    bool inspectOnly = false;
    bool dryRun = false;
    bool patchMinOS = false;
    bool inPlace = false;
    bool flatNamespace = false;
    const char *shimsDir = "./shims";
    const char *libDir = "./build/lib";
    const char *spoofOS = NULL;

    int i = 1;
    while (i < argc && strncmp(argv[i], "--", 2) == 0) {
        if (strcmp(argv[i], "--inspect") == 0) {
            inspectOnly = true;
        } else if (strcmp(argv[i], "--dry-run") == 0) {
            dryRun = true;
        } else if (strcmp(argv[i], "--patch-min-os") == 0) {
            patchMinOS = true;
        } else if (strcmp(argv[i], "--in-place") == 0) {
            inPlace = true;
        } else if (strcmp(argv[i], "--flat-namespace") == 0) {
            flatNamespace = true;
        } else if (strcmp(argv[i], "--shims-dir") == 0 && i + 1 < argc) {
            shimsDir = argv[++i];
        } else if (strcmp(argv[i], "--lib-dir") == 0 && i + 1 < argc) {
            libDir = argv[++i];
        } else if (strcmp(argv[i], "--spoof-os") == 0 && i + 1 < argc) {
            spoofOS = argv[++i];
        } else if (strcmp(argv[i], "--help") == 0) {
            ATXPrintUsage(argv[0]);
            return 0;
        } else if (strcmp(argv[i], "--") == 0) {
            i++;
            break;
        } else {
            fprintf(stderr, "Unknown option: %s\n", argv[i]);
            ATXPrintUsage(argv[0]);
            return 2;
        }
        i++;
    }

    if (i >= argc) {
        ATXPrintUsage(argv[0]);
        return 2;
    }

    const char *targetArg = argv[i];
    char resolvedExe[ATX_MAX_PATH_LEN];
    if (ATXResolveExecutablePath(targetArg, resolvedExe, sizeof(resolvedExe)) != 0) {
        fprintf(stderr, "error: could not resolve executable from '%s'\n", targetArg);
        return 1;
    }

    char errBuf[256] = { 0 };
    ATXMachOInfo info;
    if (ATXInspectMachO(resolvedExe, &info, errBuf, sizeof(errBuf)) != 0) {
        fprintf(stderr, "error: %s\n", errBuf);
        return 1;
    }

    char absShimsBuf[PATH_MAX];
    char absLibBuf[PATH_MAX];
    const char *effShimsDir = (realpath(shimsDir, absShimsBuf) != NULL) ? absShimsBuf : shimsDir;
    const char *effLibDir = (realpath(libDir, absLibBuf) != NULL) ? absLibBuf : libDir;

    char dyldFwPath[ATX_MAX_PATH_LEN];
    char dyldLibPath[ATX_MAX_PATH_LEN];
    char dyldInsert[ATX_MAX_PATH_LEN];
    snprintf(dyldFwPath, sizeof(dyldFwPath), "%s/Frameworks", effShimsDir);
    if (!(info.needsLibCppShim || info.isSwiftBinary)) {
        char noCxxDir[ATX_MAX_PATH_LEN];
        snprintf(noCxxDir, sizeof(noCxxDir), "%s/lib-no-cxx", effShimsDir);
        if (access(noCxxDir, R_OK | X_OK) == 0) {
            snprintf(dyldLibPath, sizeof(dyldLibPath), "%s:%s", noCxxDir, effLibDir);
        } else {
            snprintf(dyldLibPath, sizeof(dyldLibPath), "%s/lib:%s", effShimsDir, effLibDir);
        }
    } else {
        snprintf(dyldLibPath, sizeof(dyldLibPath), "%s/lib:%s", effShimsDir, effLibDir);
    }
    snprintf(dyldInsert, sizeof(dyldInsert), "%s/libOSXFillins.dylib", effLibDir);

    struct stat targetStat;
    bool isAppBundle = (stat(targetArg, &targetStat) == 0 && S_ISDIR(targetStat.st_mode));

    if (patchMinOS) {
        char patchPath[ATX_MAX_PATH_LEN];
        char patchedAppPath[ATX_MAX_PATH_LEN];
        bool isShadowAppBundle = false;
        if (inPlace) {
            snprintf(patchPath, sizeof(patchPath), "%s", resolvedExe);
            if (isAppBundle) {
                char plistPath[ATX_MAX_PATH_LEN];
                snprintf(plistPath, sizeof(plistPath), "%s/Contents/Info.plist", targetArg);
                int prc = ATXPatchInfoPlistMinOS(plistPath, "10.9.0", errBuf, sizeof(errBuf));
                if (prc < 0) {
                    fprintf(stderr, "error: failed to patch Info.plist: %s\n", errBuf);
                    return 1;
                }
                if (prc > 0) {
                    printf("patched_info_plist: %s -> 10.9.0\n", plistPath);
                }
            }
        } else if (isAppBundle) {
            if (ATXPreparePatchedAppBundle(targetArg,
                                           patchedAppPath, sizeof(patchedAppPath),
                                           patchPath, sizeof(patchPath),
                                           errBuf, sizeof(errBuf)) != 0) {
                fprintf(stderr, "error: failed to prepare patched app bundle: %s\n", errBuf);
                return 1;
            }
            if (ATXWriteAppLauncherWrapper(patchedAppPath,
                                           dyldFwPath, dyldLibPath, dyldInsert,
                                           flatNamespace, spoofOS,
                                           errBuf, sizeof(errBuf)) != 0) {
                fprintf(stderr, "error: failed to write app launcher wrapper: %s\n", errBuf);
                return 1;
            }
            printf("patched_app_bundle: %s\n", patchedAppPath);
            isShadowAppBundle = true;
        } else {
            snprintf(patchPath, sizeof(patchPath), "%s.10_9_patched", resolvedExe);
            if (ATXCopyFile(resolvedExe, patchPath, errBuf, sizeof(errBuf)) != 0) {
                fprintf(stderr, "error: failed to copy binary: %s\n", errBuf);
                return 1;
            }
        }
        bool invalidatedSig = false;
        int rc = ATXPatchMinOSVersion(patchPath, 10, 9, 0, &invalidatedSig, errBuf, sizeof(errBuf));
        if (rc < 0) {
            fprintf(stderr, "error: failed to patch min OS: %s\n", errBuf);
            return 1;
        }
        if (rc > 0) {
            printf("patched_min_os: %s -> 10.9.0\n", patchPath);
            if (invalidatedSig) {
                fprintf(stderr,
                        "warning: patching LC_VERSION_MIN_MACOSX invalidated LC_CODE_SIGNATURE.\n");
            }
            snprintf(resolvedExe, sizeof(resolvedExe), "%s", patchPath);
        } else {
            printf("patched_min_os: unchanged (already <= 10.9.0)\n");
            if (isShadowAppBundle) {
                snprintf(resolvedExe, sizeof(resolvedExe), "%s", patchPath);
            }
        }
        if (inspectOnly) {
            if (ATXInspectMachO(resolvedExe, &info, errBuf, sizeof(errBuf)) != 0) {
                fprintf(stderr, "error: %s\n", errBuf);
                return 1;
            }
        }
    }

    if (inspectOnly) {
        ATXPrintReport(&info);
        return 0;
    }

    if (dryRun) {
        ATXPrintReport(&info);
        printf("DYLD_FRAMEWORK_PATH=%s\n", dyldFwPath);
        printf("DYLD_LIBRARY_PATH=%s\n", dyldLibPath);
        printf("DYLD_INSERT_LIBRARIES=%s\n", dyldInsert);
        if (flatNamespace) {
            printf("DYLD_FORCE_FLAT_NAMESPACE=1\n");
        }
        if (spoofOS != NULL) {
            printf("OSXFILLINS_SPOOF_OS=%s\n", spoofOS);
        }
        return 0;
    }

    size_t envCount = 0;
    while (environ[envCount] != NULL) envCount++;
    char **newEnv = (char **)calloc(envCount + 8, sizeof(char *));
    if (newEnv == NULL) {
        fprintf(stderr, "error: out of memory\n");
        return 1;
    }
    size_t outIdx = 0;
    for (size_t e = 0; e < envCount; e++) {
        if (strncmp(environ[e], "DYLD_FRAMEWORK_PATH=", 20) == 0 ||
            strncmp(environ[e], "DYLD_LIBRARY_PATH=", 18) == 0 ||
            strncmp(environ[e], "DYLD_INSERT_LIBRARIES=", 22) == 0 ||
            strncmp(environ[e], "DYLD_FORCE_FLAT_NAMESPACE=", 26) == 0 ||
            (spoofOS != NULL && strncmp(environ[e], "OSXFILLINS_SPOOF_OS=", 20) == 0)) {
            continue;
        }
        newEnv[outIdx++] = environ[e];
    }
    newEnv[outIdx++] = ATXMakeEnvEntry("DYLD_FRAMEWORK_PATH", dyldFwPath);
    newEnv[outIdx++] = ATXMakeEnvEntry("DYLD_LIBRARY_PATH", dyldLibPath);
    newEnv[outIdx++] = ATXMakeEnvEntry("DYLD_INSERT_LIBRARIES", dyldInsert);
    if (flatNamespace) {
        newEnv[outIdx++] = ATXMakeEnvEntry("DYLD_FORCE_FLAT_NAMESPACE", "1");
    }
    if (spoofOS != NULL) {
        newEnv[outIdx++] = ATXMakeEnvEntry("OSXFILLINS_SPOOF_OS", spoofOS);
    }
    newEnv[outIdx] = NULL;

    char **targetArgv = &argv[i];
    targetArgv[0] = resolvedExe;
    execve(resolvedExe, targetArgv, newEnv);
    perror("execve");
    return 127;
}
