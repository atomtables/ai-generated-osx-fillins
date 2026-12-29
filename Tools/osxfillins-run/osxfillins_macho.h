#ifndef OSXFILLINS_MACHO_H
#define OSXFILLINS_MACHO_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

#define ATX_MAX_PATH_LEN 1024
#define ATX_MAX_ITEMS    128

typedef struct ATXVersion {
    uint16_t major;
    uint8_t minor;
    uint8_t patch;
} ATXVersion;

typedef struct ATXMachOInfo {
    char executablePath[ATX_MAX_PATH_LEN];
    bool isValidMachO;
    bool isFat;
    bool hasX86_64;
    uint64_t sliceOffset;
    uint64_t sliceSize;

    bool hasMinOS;
    ATXVersion minOS;
    ATXVersion sdkVersion;
    uint32_t minOSFileOffset;

    bool isSwiftBinary;
    bool hasSwiftRpath;
    bool hasRestrictSection;
    bool hasCodeSignature;

    char dylibs[ATX_MAX_ITEMS][256];
    size_t dylibCount;

    char rpaths[32][256];
    size_t rpathCount;

    char missing1010Symbols[ATX_MAX_ITEMS][128];
    size_t missingSymbolCount;
} ATXMachOInfo;

/* Resolves a path: if it is a .app bundle directory, parses Contents/Info.plist
 * for CFBundleExecutable and writes <app>/Contents/MacOS/<exe>. */
int ATXResolveExecutablePath(const char *inputPath, char *outPath, size_t outSize);

/* Inspects a 64-bit Mach-O or Fat/Universal Mach-O binary. */
int ATXInspectMachO(const char *path, ATXMachOInfo *outInfo, char *errBuf, size_t errSize);

/* Patches LC_VERSION_MIN_MACOSX.version to targetMajor.targetMinor.targetPatch
 * when current minOS is greater than target. Returns 1 if patched, 0 if no
 * patch needed, or -1 on error. */
int ATXPatchMinOSVersion(const char *path,
                         uint16_t targetMajor,
                         uint8_t targetMinor,
                         uint8_t targetPatch,
                         bool *outInvalidatedSignature,
                         char *errBuf,
                         size_t errSize);

/* Copies a file from srcPath to dstPath preserving executable mode bits. */
int ATXCopyFile(const char *srcPath, const char *dstPath, char *errBuf, size_t errSize);

/* Returns true if symbolName matches the compiled-in catalog of known
 * OS X 10.10-only symbols commonly referenced by 10.10 apps/Swift binaries. */
bool ATXIsKnown1010OnlySymbol(const char *symbolName);

#if defined(__cplusplus)
}
#endif

#endif /* OSXFILLINS_MACHO_H */
