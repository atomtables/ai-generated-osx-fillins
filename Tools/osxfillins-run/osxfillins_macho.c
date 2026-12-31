#include "osxfillins_macho.h"

#include <ctype.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

/* Portable Mach-O constants and structs (zero Apple-only header dependencies). */
#define ATX_MH_MAGIC_64          0xfeedfacfU
#define ATX_FAT_MAGIC            0xcafebabeU
#define ATX_FAT_CIGAM            0xbebafecaU
#define ATX_CPU_TYPE_X86_64      0x01000007U

#define ATX_LC_SYMTAB            0x00000002U
#define ATX_LC_LOAD_DYLIB        0x0000000cU
#define ATX_LC_LOAD_WEAK_DYLIB   0x80000018U
#define ATX_LC_REEXPORT_DYLIB    0x8000001fU
#define ATX_LC_SEGMENT_64        0x00000019U
#define ATX_LC_RPATH             0x8000001cU
#define ATX_LC_VERSION_MIN_MACOSX 0x00000024U
#define ATX_LC_CODE_SIGNATURE    0x0000001dU

#define ATX_N_EXT                0x01U
#define ATX_N_TYPE               0x0eU
#define ATX_N_UNDF               0x00U

typedef struct {
    uint32_t magic;
    uint32_t nfat_arch;
} ATXFatHeader;

typedef struct {
    uint32_t cputype;
    uint32_t cpusubtype;
    uint32_t offset;
    uint32_t size;
    uint32_t align;
} ATXFatArch;

typedef struct {
    uint32_t magic;
    uint32_t cputype;
    uint32_t cpusubtype;
    uint32_t filetype;
    uint32_t ncmds;
    uint32_t sizeofcmds;
    uint32_t flags;
    uint32_t reserved;
} ATXMachHeader64;

typedef struct {
    uint32_t cmd;
    uint32_t cmdsize;
} ATXLoadCommand;

typedef struct {
    uint32_t cmd;
    uint32_t cmdsize;
    uint32_t name_offset;
    uint32_t timestamp;
    uint32_t current_version;
    uint32_t compatibility_version;
} ATXDylibCommand;

typedef struct {
    uint32_t cmd;
    uint32_t cmdsize;
    uint32_t path_offset;
} ATXRpathCommand;

typedef struct {
    uint32_t cmd;
    uint32_t cmdsize;
    uint32_t version;
    uint32_t sdk;
} ATXVersionMinCommand;

typedef struct {
    uint32_t cmd;
    uint32_t cmdsize;
    uint32_t dataoff;
    uint32_t datasize;
} ATXLinkeditDataCommand;

typedef struct {
    uint32_t cmd;
    uint32_t cmdsize;
    char segname[16];
    uint64_t vmaddr;
    uint64_t vmsize;
    uint64_t fileoff;
    uint64_t filesize;
    int32_t maxprot;
    int32_t initprot;
    uint32_t nsects;
    uint32_t flags;
} ATXSegmentCommand64;

typedef struct {
    char sectname[16];
    char segname[16];
    uint64_t addr;
    uint64_t size;
    uint32_t offset;
    uint32_t align;
    uint32_t reloff;
    uint32_t nreloc;
    uint32_t flags;
    uint32_t reserved1;
    uint32_t reserved2;
    uint32_t reserved3;
} ATXSection64;

typedef struct {
    uint32_t cmd;
    uint32_t cmdsize;
    uint32_t symoff;
    uint32_t nsyms;
    uint32_t stroff;
    uint32_t strsize;
} ATXSymtabCommand;

typedef struct {
    uint32_t n_strx;
    uint8_t n_type;
    uint8_t n_sect;
    uint16_t n_desc;
    uint64_t n_value;
} ATXNlist64;

static uint32_t ATXReadBE32(uint32_t v)
{
    return ((v & 0x000000ffU) << 24) |
           ((v & 0x0000ff00U) << 8)  |
           ((v & 0x00ff0000U) >> 8)  |
           ((v & 0xff000000U) >> 24);
}

static void ATXSetError(char *errBuf, size_t errSize, const char *msg)
{
    if (errBuf != NULL && errSize > 0) {
        snprintf(errBuf, errSize, "%s", msg);
    }
}

static void ATXDecodeVersion(uint32_t encoded, ATXVersion *outVersion)
{
    outVersion->major = (uint16_t)((encoded >> 16) & 0xffffU);
    outVersion->minor = (uint8_t)((encoded >> 8) & 0xffU);
    outVersion->patch = (uint8_t)(encoded & 0xffU);
}

static uint32_t ATXEncodeVersion(uint16_t major, uint8_t minor, uint8_t patch)
{
    return ((uint32_t)major << 16) | ((uint32_t)minor << 8) | (uint32_t)patch;
}

static int ATXCompareVersion(const ATXVersion *a, uint16_t major, uint8_t minor, uint8_t patch)
{
    if (a->major != major) return (a->major > major) ? 1 : -1;
    if (a->minor != minor) return (a->minor > minor) ? 1 : -1;
    if (a->patch != patch) return (a->patch > patch) ? 1 : -1;
    return 0;
}


static const char * const kATKnown1010Symbols[] = {
    /* libobjc / Swift */
    "_objc_readClassPair",
    "_object_isClass",
    /* libdispatch / QoS */
    "_dispatch_block_create",
    "_dispatch_block_create_with_qos_class",
    "_dispatch_block_perform",
    "_dispatch_block_wait",
    "_dispatch_block_notify",
    "_dispatch_block_cancel",
    "_dispatch_block_testcancel",
    "_dispatch_queue_attr_make_with_qos_class",
    "_dispatch_queue_get_qos_class",
    "_qos_class_self",
    "_qos_class_main",
    "_pthread_set_qos_class_self_np",
    "_pthread_get_qos_class_np",
    "_pthread_attr_set_qos_class_np",
    "_pthread_attr_get_qos_class_np",
    "_pthread_override_qos_class_start_np",
    "_pthread_override_qos_class_end_np",
    "_os_retain",
    "_os_release",
    /* libsystem_c / kernel / crypto / xattr / trace */
    "_fdopendir",
    "_openat",
    "_fstatat",
    "_unlinkat",
    "_mkdirat",
    "_renameat",
    "_faccessat",
    "_fchmodat",
    "_fchownat",
    "_linkat",
    "_symlinkat",
    "_readlinkat",
    "_getattrlistat",
    "_getattrlistbulk",
    "_CCRandomGenerateBytes",
    "_notify_is_valid_token",
    "_xattr_name_with_flags",
    "_xattr_flags_from_name",
    "_os_activity_end",
    "_os_activity_get_active",
    "__os_activity_initiate",
    "__os_activity_start",
    "_abort_report_np",
    /* CoreFoundation / CoreMedia / LaunchServices / CoreText / Security */
    "_NSURLQuarantinePropertiesKey",
    "_CMSampleBufferCreateReady",
    "_CMSampleBufferCreateReadyWithImageBuffer",
    "_CMAudioSampleBufferCreateReadyWithPacketDescriptions",
    "_CFBundleCopyLocalizedStringForLocalization",
    "_LSCopyDefaultApplicationURLForURL",
    "_LSCopyDefaultApplicationURLForContentType",
    "_LSCopyApplicationURLsForBundleIdentifier",
    "_UTTypeCopyAllTagsWithClass",
    "_UTTypeIsDeclared",
    "_UTTypeIsDynamic",
    "_kUTTypeJSON",
    "_CTRubyAnnotationCreate",
    "_SecAccessControlCreateWithFlags",
    /* Foundation / AppKit / Secondary ObjC classes */
    "_OBJC_CLASS_$_NSURLQueryItem",
    "_OBJC_CLASS_$_NSDateComponentsFormatter",
    "_OBJC_CLASS_$_NSDateIntervalFormatter",
    "_OBJC_CLASS_$_NSLengthFormatter",
    "_OBJC_CLASS_$_NSMassFormatter",
    "_OBJC_CLASS_$_NSEnergyFormatter",
    "_OBJC_CLASS_$_NSBackgroundActivityScheduler",
    "_OBJC_CLASS_$_NSFileAccessIntent",
    "_OBJC_CLASS_$_NSUserActivity",
    "_OBJC_CLASS_$_NSUserNotificationAction",
    "_OBJC_CLASS_$_NSVisualEffectView",
    "_OBJC_CLASS_$_NSGestureRecognizer",
    "_OBJC_CLASS_$_NSClickGestureRecognizer",
    "_OBJC_CLASS_$_NSPanGestureRecognizer",
    "_OBJC_CLASS_$_NSStoryboard",
    "_OBJC_CLASS_$_NSStoryboardSegue",
    "_OBJC_CLASS_$_NSSplitViewController",
    "_OBJC_CLASS_$_NSSplitViewItem",
    "_OBJC_CLASS_$_NSTabViewController",
    "_OBJC_CLASS_$_NSTitlebarAccessoryViewController",
    "_OBJC_CLASS_$_NSStatusBarButton",
    "_OBJC_CLASS_$_NSPathControlItem",
    "_OBJC_CLASS_$_NSAccessibilityElement",
    "_OBJC_CLASS_$_NSBatchUpdateRequest",
    "_OBJC_CLASS_$_NSAsynchronousFetchRequest",
    "_OBJC_CLASS_$_CWWiFiClient",
    "_OBJC_CLASS_$_CLCircularRegion",
    "_OBJC_CLASS_$_SCNAction",
    "_OBJC_CLASS_$_LAContext",
    "_OBJC_CLASS_$_NCWidgetController",
};

bool ATXIsKnown1010OnlySymbol(const char *symbolName)
{
    if (symbolName == NULL || symbolName[0] == '\0') {
        return false;
    }
    size_t count = sizeof(kATKnown1010Symbols) / sizeof(kATKnown1010Symbols[0]);
    for (size_t i = 0; i < count; i++) {
        if (strcmp(symbolName, kATKnown1010Symbols[i]) == 0) {
            return true;
        }
    }
    if (strstr(symbolName, "__time_get_c_storage") != NULL) {
        return true;
    }
    return false;
}

static bool ATXExtractPlistExecutable(const char *plistPath, char *outName, size_t outSize)
{
    FILE *fp = fopen(plistPath, "rb");
    if (fp == NULL) {
        return false;
    }
    if (fseek(fp, 0, SEEK_END) != 0) {
        fclose(fp);
        return false;
    }
    long len = ftell(fp);
    if (len <= 0 || len > 1024 * 1024) {
        fclose(fp);
        return false;
    }
    rewind(fp);
    char *buf = (char *)malloc((size_t)len + 1);
    if (buf == NULL) {
        fclose(fp);
        return false;
    }
    size_t nread = fread(buf, 1, (size_t)len, fp);
    fclose(fp);
    buf[nread] = '\0';

    const char *key = strstr(buf, "<key>CFBundleExecutable</key>");
    if (key == NULL) {
        free(buf);
        return false;
    }
    const char *sStart = strstr(key, "<string>");
    if (sStart == NULL) {
        free(buf);
        return false;
    }
    sStart += strlen("<string>");
    const char *sEnd = strstr(sStart, "</string>");
    if (sEnd == NULL || sEnd <= sStart) {
        free(buf);
        return false;
    }
    size_t nameLen = (size_t)(sEnd - sStart);
    if (nameLen >= outSize) {
        nameLen = outSize - 1;
    }
    memcpy(outName, sStart, nameLen);
    outName[nameLen] = '\0';
    free(buf);
    return nameLen > 0;
}

int ATXResolveExecutablePath(const char *inputPath, char *outPath, size_t outSize)
{
    if (inputPath == NULL || outPath == NULL || outSize == 0) {
        return -1;
    }
    struct stat st;
    if (stat(inputPath, &st) != 0) {
        return -1;
    }
    if (!S_ISDIR(st.st_mode)) {
        if (strlen(inputPath) >= outSize) return -1;
        snprintf(outPath, outSize, "%s", inputPath);
        return 0;
    }

    char plistPath[ATX_MAX_PATH_LEN];
    char exeName[256];
    int n = snprintf(plistPath, sizeof(plistPath), "%s/Contents/Info.plist", inputPath);
    if (n <= 0 || (size_t)n >= sizeof(plistPath)) {
        return -1;
    }
    if (!ATXExtractPlistExecutable(plistPath, exeName, sizeof(exeName))) {
        return -1;
    }
    n = snprintf(outPath, outSize, "%s/Contents/MacOS/%s", inputPath, exeName);
    if (n <= 0 || (size_t)n >= outSize) {
        return -1;
    }
    return 0;
}


int ATXInspectMachO(const char *path, ATXMachOInfo *outInfo, char *errBuf, size_t errSize)
{
    if (path == NULL || outInfo == NULL) {
        ATXSetError(errBuf, errSize, "Invalid argument.");
        return -1;
    }
    memset(outInfo, 0, sizeof(*outInfo));
    snprintf(outInfo->executablePath, sizeof(outInfo->executablePath), "%s", path);

    int fd = open(path, O_RDONLY);
    if (fd < 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }

    struct stat st;
    if (fstat(fd, &st) != 0 || st.st_size < (off_t)sizeof(ATXFatHeader)) {
        close(fd);
        ATXSetError(errBuf, errSize, "File is too small to be a Mach-O binary.");
        return -1;
    }

    uint64_t fileSize = (uint64_t)st.st_size;
    uint32_t magic = 0;
    if (pread(fd, &magic, sizeof(magic), 0) != sizeof(magic)) {
        close(fd);
        ATXSetError(errBuf, errSize, "Failed to read Mach-O magic.");
        return -1;
    }

    uint64_t sliceOffset = 0;
    uint64_t sliceSize = fileSize;

    if (magic == ATX_FAT_MAGIC || magic == ATX_FAT_CIGAM) {
        outInfo->isFat = true;
        ATXFatHeader fh;
        if (pread(fd, &fh, sizeof(fh), 0) != sizeof(fh)) {
            close(fd);
            ATXSetError(errBuf, errSize, "Failed to read Fat header.");
            return -1;
        }
        bool swap = (magic == ATX_FAT_CIGAM);
        uint32_t nfat = swap ? ATXReadBE32(fh.nfat_arch) : fh.nfat_arch;
        bool found = false;
        for (uint32_t i = 0; i < nfat && i < 16; i++) {
            ATXFatArch arch;
            off_t off = (off_t)(sizeof(ATXFatHeader) + i * sizeof(ATXFatArch));
            if (pread(fd, &arch, sizeof(arch), off) != sizeof(arch)) {
                break;
            }
            uint32_t cputype = swap ? ATXReadBE32(arch.cputype) : arch.cputype;
            if (cputype == ATX_CPU_TYPE_X86_64) {
                sliceOffset = swap ? ATXReadBE32(arch.offset) : arch.offset;
                sliceSize = swap ? ATXReadBE32(arch.size) : arch.size;
                outInfo->hasX86_64 = true;
                found = true;
                break;
            }
        }
        if (!found) {
            close(fd);
            ATXSetError(errBuf, errSize, "Fat binary contains no x86_64 slice.");
            return -1;
        }
    }

    if (sliceOffset + sizeof(ATXMachHeader64) > fileSize) {
        close(fd);
        ATXSetError(errBuf, errSize, "Truncated Mach-O header.");
        return -1;
    }

    ATXMachHeader64 mh;
    if (pread(fd, &mh, sizeof(mh), (off_t)sliceOffset) != sizeof(mh)) {
        close(fd);
        ATXSetError(errBuf, errSize, "Failed to read Mach-O 64-bit header.");
        return -1;
    }
    if (mh.magic != ATX_MH_MAGIC_64) {
        close(fd);
        ATXSetError(errBuf, errSize, "Unsupported binary format (expected 64-bit Mach-O).");
        return -1;
    }

    outInfo->isValidMachO = true;
    outInfo->hasX86_64 = (mh.cputype == ATX_CPU_TYPE_X86_64);
    outInfo->sliceOffset = sliceOffset;
    outInfo->sliceSize = sliceSize;

    uint64_t cmdsStart = sliceOffset + sizeof(ATXMachHeader64);
    if (cmdsStart + mh.sizeofcmds > fileSize) {
        close(fd);
        ATXSetError(errBuf, errSize, "Truncated Mach-O load commands.");
        return -1;
    }

    uint8_t *cmds = (uint8_t *)malloc(mh.sizeofcmds);
    if (cmds == NULL) {
        close(fd);
        ATXSetError(errBuf, errSize, "Out of memory reading load commands.");
        return -1;
    }
    if (pread(fd, cmds, mh.sizeofcmds, (off_t)cmdsStart) != (ssize_t)mh.sizeofcmds) {
        free(cmds);
        close(fd);
        ATXSetError(errBuf, errSize, "Failed to read load commands.");
        return -1;
    }

    uint32_t offset = 0;
    for (uint32_t i = 0; i < mh.ncmds && offset + sizeof(ATXLoadCommand) <= mh.sizeofcmds; i++) {
        ATXLoadCommand *lc = (ATXLoadCommand *)(cmds + offset);
        if (lc->cmdsize < sizeof(ATXLoadCommand) || offset + lc->cmdsize > mh.sizeofcmds) {
            break;
        }

        if (lc->cmd == ATX_LC_VERSION_MIN_MACOSX && lc->cmdsize >= sizeof(ATXVersionMinCommand)) {
            ATXVersionMinCommand *vm = (ATXVersionMinCommand *)lc;
            outInfo->hasMinOS = true;
            ATXDecodeVersion(vm->version, &outInfo->minOS);
            ATXDecodeVersion(vm->sdk, &outInfo->sdkVersion);
            outInfo->minOSFileOffset = (uint32_t)(cmdsStart + offset);
        } else if (lc->cmd == ATX_LC_CODE_SIGNATURE) {
            outInfo->hasCodeSignature = true;
        } else if ((lc->cmd == ATX_LC_LOAD_DYLIB ||
                    lc->cmd == ATX_LC_LOAD_WEAK_DYLIB ||
                    lc->cmd == ATX_LC_REEXPORT_DYLIB) &&
                   lc->cmdsize >= sizeof(ATXDylibCommand)) {
            ATXDylibCommand *dl = (ATXDylibCommand *)lc;
            if (dl->name_offset < lc->cmdsize) {
                const char *name = (const char *)(cmds + offset + dl->name_offset);
                size_t maxLen = lc->cmdsize - dl->name_offset;
                if (outInfo->dylibCount < ATX_MAX_ITEMS) {
                    size_t nlen = strnlen(name, maxLen);
                    if (nlen >= sizeof(outInfo->dylibs[0])) nlen = sizeof(outInfo->dylibs[0]) - 1;
                    memcpy(outInfo->dylibs[outInfo->dylibCount], name, nlen);
                    outInfo->dylibs[outInfo->dylibCount][nlen] = '\0';
                    if (strstr(outInfo->dylibs[outInfo->dylibCount], "libswift") != NULL) {
                        outInfo->isSwiftBinary = true;
                        outInfo->needsLibCppShim = true;
                    }
                    if (strstr(outInfo->dylibs[outInfo->dylibCount], "libc++.1.dylib") != NULL) {
                        outInfo->linksLibCpp = true;
                    }
                    outInfo->dylibCount++;
                }
            }
        } else if (lc->cmd == ATX_LC_RPATH && lc->cmdsize >= sizeof(ATXRpathCommand)) {
            ATXRpathCommand *rp = (ATXRpathCommand *)lc;
            if (rp->path_offset < lc->cmdsize && outInfo->rpathCount < 32) {
                const char *rpath = (const char *)(cmds + offset + rp->path_offset);
                size_t maxLen = lc->cmdsize - rp->path_offset;
                size_t rlen = strnlen(rpath, maxLen);
                if (rlen >= sizeof(outInfo->rpaths[0])) rlen = sizeof(outInfo->rpaths[0]) - 1;
                memcpy(outInfo->rpaths[outInfo->rpathCount], rpath, rlen);
                outInfo->rpaths[outInfo->rpathCount][rlen] = '\0';
                if (strstr(outInfo->rpaths[outInfo->rpathCount], "Frameworks") != NULL) {
                    outInfo->hasSwiftRpath = true;
                }
                outInfo->rpathCount++;
            }
        } else if (lc->cmd == ATX_LC_SEGMENT_64 && lc->cmdsize >= sizeof(ATXSegmentCommand64)) {
            ATXSegmentCommand64 *seg = (ATXSegmentCommand64 *)lc;
            uint32_t sOff = offset + (uint32_t)sizeof(ATXSegmentCommand64);
            for (uint32_t s = 0; s < seg->nsects && sOff + sizeof(ATXSection64) <= offset + lc->cmdsize; s++) {
                ATXSection64 *sect = (ATXSection64 *)(cmds + sOff);
                if (strncmp(sect->sectname, "__swift", 7) == 0) {
                    outInfo->isSwiftBinary = true;
                    outInfo->needsLibCppShim = true;
                }
                if (strncmp(sect->segname, "__RESTRICT", 10) == 0 &&
                    strncmp(sect->sectname, "__restrict", 10) == 0) {
                    outInfo->hasRestrictSection = true;
                }
                sOff += (uint32_t)sizeof(ATXSection64);
            }
        } else if (lc->cmd == ATX_LC_SYMTAB && lc->cmdsize >= sizeof(ATXSymtabCommand)) {
            ATXSymtabCommand *stCmd = (ATXSymtabCommand *)lc;
            uint64_t symTableOff = sliceOffset + stCmd->symoff;
            uint64_t strTableOff = sliceOffset + stCmd->stroff;
            if (stCmd->nsyms > 0 && stCmd->strsize > 0 &&
                symTableOff + (uint64_t)stCmd->nsyms * sizeof(ATXNlist64) <= fileSize &&
                strTableOff + stCmd->strsize <= fileSize) {
                ATXNlist64 *syms = (ATXNlist64 *)malloc((size_t)stCmd->nsyms * sizeof(ATXNlist64));
                char *strs = (char *)malloc(stCmd->strsize);
                if (syms != NULL && strs != NULL &&
                    pread(fd, syms, (size_t)stCmd->nsyms * sizeof(ATXNlist64), (off_t)symTableOff) ==
                        (ssize_t)((size_t)stCmd->nsyms * sizeof(ATXNlist64)) &&
                    pread(fd, strs, stCmd->strsize, (off_t)strTableOff) == (ssize_t)stCmd->strsize) {
                    for (uint32_t k = 0; k < stCmd->nsyms; k++) {
                        if ((syms[k].n_type & ATX_N_EXT) &&
                            ((syms[k].n_type & ATX_N_TYPE) == ATX_N_UNDF) &&
                            syms[k].n_strx < stCmd->strsize) {
                            const char *sname = strs + syms[k].n_strx;
                            if (strstr(sname, "__time_get_c_storage") != NULL) {
                                outInfo->needsLibCppShim = true;
                            }
                            if (ATXIsKnown1010OnlySymbol(sname) &&
                                outInfo->missingSymbolCount < ATX_MAX_ITEMS) {
                                bool dup = false;
                                for (size_t d = 0; d < outInfo->missingSymbolCount; d++) {
                                    if (strcmp(outInfo->missing1010Symbols[d], sname) == 0) {
                                        dup = true;
                                        break;
                                    }
                                }
                                if (!dup) {
                                    snprintf(outInfo->missing1010Symbols[outInfo->missingSymbolCount],
                                             sizeof(outInfo->missing1010Symbols[0]),
                                             "%s", sname);
                                    outInfo->missingSymbolCount++;
                                }
                            }
                        }
                    }
                }
                free(syms);
                free(strs);
            }
        }

        offset += lc->cmdsize;
    }

    free(cmds);
    close(fd);
    return 0;
}


int ATXPatchMinOSVersion(const char *path,
                         uint16_t targetMajor,
                         uint8_t targetMinor,
                         uint8_t targetPatch,
                         bool *outInvalidatedSignature,
                         char *errBuf,
                         size_t errSize)
{
    if (outInvalidatedSignature != NULL) {
        *outInvalidatedSignature = false;
    }
    ATXMachOInfo info;
    if (ATXInspectMachO(path, &info, errBuf, errSize) != 0) {
        return -1;
    }
    if (!info.hasMinOS) {
        return 0;
    }
    if (ATXCompareVersion(&info.minOS, targetMajor, targetMinor, targetPatch) <= 0) {
        return 0;
    }

    int fd = open(path, O_RDWR);
    if (fd < 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }

    ATXVersionMinCommand vm;
    if (pread(fd, &vm, sizeof(vm), (off_t)info.minOSFileOffset) != sizeof(vm)) {
        close(fd);
        ATXSetError(errBuf, errSize, "Failed to read LC_VERSION_MIN_MACOSX.");
        return -1;
    }

    vm.version = ATXEncodeVersion(targetMajor, targetMinor, targetPatch);
    if (pwrite(fd, &vm, sizeof(vm), (off_t)info.minOSFileOffset) != sizeof(vm)) {
        close(fd);
        ATXSetError(errBuf, errSize, "Failed to write patched LC_VERSION_MIN_MACOSX.");
        return -1;
    }

    close(fd);
    if (outInvalidatedSignature != NULL) {
        *outInvalidatedSignature = info.hasCodeSignature;
    }
    return 1;
}

int ATXStripCodeSignature(const char *path, char *errBuf, size_t errSize)
{
    ATXMachOInfo info;
    if (ATXInspectMachO(path, &info, errBuf, errSize) != 0) {
        return -1;
    }
    if (!info.isValidMachO) {
        ATXSetError(errBuf, errSize, "Invalid Mach-O binary.");
        return -1;
    }
    if (!info.hasCodeSignature) {
        return 0;
    }

    int fd = open(path, O_RDWR);
    if (fd < 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }

    struct stat st;
    if (fstat(fd, &st) != 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        close(fd);
        return -1;
    }
    uint64_t fileSize = (uint64_t)st.st_size;

    ATXMachHeader64 mh;
    if (pread(fd, &mh, sizeof(mh), (off_t)info.sliceOffset) != sizeof(mh)) {
        ATXSetError(errBuf, errSize, "Failed to read Mach-O 64-bit header.");
        close(fd);
        return -1;
    }

    uint32_t origSizeOfCmds = mh.sizeofcmds;
    uint64_t cmdsStart = info.sliceOffset + sizeof(ATXMachHeader64);
    if (origSizeOfCmds == 0 || cmdsStart + origSizeOfCmds > fileSize) {
        ATXSetError(errBuf, errSize, "Invalid Mach-O load commands size.");
        close(fd);
        return -1;
    }

    uint8_t *cmds = (uint8_t *)malloc(origSizeOfCmds);
    if (cmds == NULL) {
        ATXSetError(errBuf, errSize, "Out of memory reading load commands.");
        close(fd);
        return -1;
    }
    if (pread(fd, cmds, origSizeOfCmds, (off_t)cmdsStart) != (ssize_t)origSizeOfCmds) {
        ATXSetError(errBuf, errSize, "Failed to read load commands.");
        free(cmds);
        close(fd);
        return -1;
    }

    bool hasLinkedit = false;
    uint32_t linkeditOff = 0;
    bool hasCodeSig = false;
    uint32_t csOff = 0;
    uint32_t csCmdSize = 0;
    uint32_t dataoff = 0;
    uint32_t datasize = 0;

    uint32_t offset = 0;
    for (uint32_t i = 0; i < mh.ncmds && offset + sizeof(ATXLoadCommand) <= origSizeOfCmds; i++) {
        ATXLoadCommand *lc = (ATXLoadCommand *)(cmds + offset);
        if (lc->cmdsize < sizeof(ATXLoadCommand) || offset + lc->cmdsize > origSizeOfCmds) {
            break;
        }
        if (lc->cmd == ATX_LC_SEGMENT_64 && lc->cmdsize >= sizeof(ATXSegmentCommand64)) {
            ATXSegmentCommand64 *seg = (ATXSegmentCommand64 *)lc;
            if (strcmp(seg->segname, "__LINKEDIT") == 0) {
                hasLinkedit = true;
                linkeditOff = offset;
            }
        } else if (lc->cmd == ATX_LC_CODE_SIGNATURE && lc->cmdsize >= sizeof(ATXLinkeditDataCommand)) {
            ATXLinkeditDataCommand *cs = (ATXLinkeditDataCommand *)lc;
            hasCodeSig = true;
            csOff = offset;
            csCmdSize = lc->cmdsize;
            dataoff = cs->dataoff;
            datasize = cs->datasize;
        }
        offset += lc->cmdsize;
    }

    if (!hasCodeSig) {
        free(cmds);
        close(fd);
        return 0;
    }

    if (csOff + csCmdSize < origSizeOfCmds) {
        memmove(cmds + csOff, cmds + csOff + csCmdSize, origSizeOfCmds - (csOff + csCmdSize));
    }
    memset(cmds + origSizeOfCmds - csCmdSize, 0, csCmdSize);

    if (hasLinkedit && linkeditOff > csOff) {
        linkeditOff -= csCmdSize;
    }
    mh.ncmds -= 1;
    mh.sizeofcmds -= csCmdSize;

    bool shouldTruncate = false;
    uint64_t newFileSize = fileSize;

    if (hasLinkedit) {
        ATXSegmentCommand64 *le = (ATXSegmentCommand64 *)(cmds + linkeditOff);
        if (datasize > 0 &&
            (uint64_t)dataoff + (uint64_t)datasize == le->fileoff + le->filesize &&
            le->filesize >= datasize) {
            le->filesize -= datasize;
            uint64_t roundedVM = (le->filesize > 0) ? ((le->filesize + 4095ULL) & ~4095ULL) : 0;
            if (roundedVM < le->vmsize) {
                le->vmsize = roundedVM;
            }
            if (!info.isFat && (uint64_t)dataoff + (uint64_t)datasize == fileSize) {
                shouldTruncate = true;
                newFileSize = (uint64_t)dataoff;
            }
        }
    }

    if (pwrite(fd, &mh, sizeof(mh), (off_t)info.sliceOffset) != sizeof(mh) ||
        pwrite(fd, cmds, origSizeOfCmds, (off_t)cmdsStart) != (ssize_t)origSizeOfCmds) {
        ATXSetError(errBuf, errSize, "Failed to write stripped Mach-O header.");
        free(cmds);
        close(fd);
        return -1;
    }

    if (shouldTruncate && ftruncate(fd, (off_t)newFileSize) != 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        free(cmds);
        close(fd);
        return -1;
    }

    free(cmds);
    close(fd);
    return 1;
}

int ATXCopyFile(const char *srcPath, const char *dstPath, char *errBuf, size_t errSize)
{
    struct stat st;
    if (stat(srcPath, &st) != 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }
    int inFd = open(srcPath, O_RDONLY);
    if (inFd < 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }
    int outFd = open(dstPath, O_WRONLY | O_CREAT | O_TRUNC, st.st_mode & 0777);
    if (outFd < 0) {
        int saved = errno;
        close(inFd);
        ATXSetError(errBuf, errSize, strerror(saved));
        return -1;
    }

    uint8_t buf[16384];
    ssize_t n;
    while ((n = read(inFd, buf, sizeof(buf))) > 0) {
        ssize_t written = 0;
        while (written < n) {
            ssize_t w = write(outFd, buf + written, (size_t)(n - written));
            if (w < 0) {
                int saved = errno;
                close(inFd);
                close(outFd);
                ATXSetError(errBuf, errSize, strerror(saved));
                return -1;
            }
            written += w;
        }
    }
    close(inFd);
    close(outFd);
    return (n < 0) ? -1 : 0;
}

static bool ATXParseSimpleVersion(const char *str, long *outMajor, long *outMinor, long *outPatch)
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

static char *ATXReadWholeFile(const char *path, size_t *outLen, char *errBuf, size_t errSize)
{
    FILE *fp = fopen(path, "rb");
    if (fp == NULL) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return NULL;
    }
    if (fseek(fp, 0, SEEK_END) != 0) {
        fclose(fp);
        ATXSetError(errBuf, errSize, "Failed to seek file.");
        return NULL;
    }
    long len = ftell(fp);
    if (len < 0 || len > 4 * 1024 * 1024) {
        fclose(fp);
        ATXSetError(errBuf, errSize, "Plist file size out of range.");
        return NULL;
    }
    rewind(fp);
    char *buf = (char *)malloc((size_t)len + 1);
    if (buf == NULL) {
        fclose(fp);
        ATXSetError(errBuf, errSize, "Out of memory.");
        return NULL;
    }
    size_t nread = fread(buf, 1, (size_t)len, fp);
    fclose(fp);
    buf[nread] = '\0';
    if (outLen != NULL) {
        *outLen = nread;
    }
    return buf;
}

static int ATXWriteWholeFile(const char *path, const char *buf, size_t len, char *errBuf, size_t errSize)
{
    int fd = open(path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }
    size_t written = 0;
    while (written < len) {
        ssize_t w = write(fd, buf + written, len - written);
        if (w < 0) {
            int saved = errno;
            close(fd);
            ATXSetError(errBuf, errSize, strerror(saved));
            return -1;
        }
        written += (size_t)w;
    }
    close(fd);
    return 0;
}


int ATXPatchInfoPlistMinOS(const char *plistPath,
                           const char *targetVersion,
                           char *errBuf,
                           size_t errSize)
{
    if (plistPath == NULL || targetVersion == NULL || targetVersion[0] == '\0') {
        ATXSetError(errBuf, errSize, "Invalid argument.");
        return -1;
    }

    size_t len = 0;
    char *buf = ATXReadWholeFile(plistPath, &len, errBuf, errSize);
    if (buf == NULL) {
        return -1;
    }

#if defined(__APPLE__)
    if (len >= 6 && memcmp(buf, "bplist", 6) == 0) {
        free(buf);
        pid_t pid = fork();
        if (pid < 0) {
            ATXSetError(errBuf, errSize, strerror(errno));
            return -1;
        }
        if (pid == 0) {
            char *args[] = { "/usr/bin/plutil", "-convert", "xml1", (char *)plistPath, NULL };
            execv("/usr/bin/plutil", args);
            _exit(127);
        }
        int status = 0;
        if (waitpid(pid, &status, 0) < 0 || !WIFEXITED(status) || WEXITSTATUS(status) != 0) {
            ATXSetError(errBuf, errSize, "Failed to convert binary plist to XML.");
            return -1;
        }
        buf = ATXReadWholeFile(plistPath, &len, errBuf, errSize);
        if (buf == NULL) {
            return -1;
        }
    }
#endif

    bool modified = false;
    const char *minKey = "<key>LSMinimumSystemVersion</key>";
    char *keyPos = strstr(buf, minKey);
    if (keyPos != NULL) {
        char *sStart = strstr(keyPos + strlen(minKey), "<string>");
        char *sEnd = (sStart != NULL) ? strstr(sStart, "</string>") : NULL;
        if (sStart != NULL && sEnd != NULL && sEnd > sStart) {
            char *valStart = sStart + strlen("<string>");
            size_t valLen = (size_t)(sEnd - valStart);
            char verBuf[64];
            if (valLen < sizeof(verBuf)) {
                memcpy(verBuf, valStart, valLen);
                verBuf[valLen] = '\0';
                long maj = 0, min = 0, pat = 0;
                if (ATXParseSimpleVersion(verBuf, &maj, &min, &pat) &&
                    (maj > 10 || (maj == 10 && min > 9))) {
                    size_t repLen = strlen(targetVersion);
                    size_t prefixLen = (size_t)(valStart - buf);
                    size_t suffixLen = len - (size_t)(sEnd - buf);
                    size_t newLen = prefixLen + repLen + suffixLen;
                    char *newBuf = (char *)malloc(newLen + 1);
                    if (newBuf == NULL) {
                        free(buf);
                        ATXSetError(errBuf, errSize, "Out of memory.");
                        return -1;
                    }
                    memcpy(newBuf, buf, prefixLen);
                    memcpy(newBuf + prefixLen, targetVersion, repLen);
                    memcpy(newBuf + prefixLen + repLen, sEnd, suffixLen + 1);
                    free(buf);
                    buf = newBuf;
                    len = newLen;
                    modified = true;
                }
            }
        }
    }

    const char *buildKey = "<key>LSMinimumProductBuildVersion</key>";
    char *bKeyPos = strstr(buf, buildKey);
    if (bKeyPos != NULL) {
        char *sStart = strstr(bKeyPos + strlen(buildKey), "<string>");
        char *sEnd = (sStart != NULL) ? strstr(sStart, "</string>") : NULL;
        if (sStart != NULL && sEnd != NULL && sEnd > sStart) {
            char *endAfter = sEnd + strlen("</string>");
            size_t prefixLen = (size_t)(bKeyPos - buf);
            size_t suffixLen = len - (size_t)(endAfter - buf);
            memmove(buf + prefixLen, endAfter, suffixLen + 1);
            len = prefixLen + suffixLen;
            modified = true;
        }
    }

    int rc = 0;
    if (modified) {
        if (ATXWriteWholeFile(plistPath, buf, len, errBuf, errSize) != 0) {
            rc = -1;
        } else {
            rc = 1;
        }
    }
    free(buf);
    return rc;
}

static int ATXEnsureDir(const char *path, char *errBuf, size_t errSize)
{
    if (mkdir(path, 0755) == 0 || errno == EEXIST) {
        return 0;
    }
    ATXSetError(errBuf, errSize, strerror(errno));
    return -1;
}

static int ATXReplaceSymlink(const char *target, const char *linkPath, char *errBuf, size_t errSize)
{
    struct stat st;
    if (lstat(linkPath, &st) == 0) {
        if (S_ISLNK(st.st_mode)) {
            if (unlink(linkPath) != 0) {
                ATXSetError(errBuf, errSize, strerror(errno));
                return -1;
            }
        } else {
            return 0;
        }
    }
    if (symlink(target, linkPath) != 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }
    return 0;
}


int ATXPreparePatchedAppBundle(const char *origAppPath,
                               char *outPatchedAppPath,
                               size_t outAppSize,
                               char *outExePath,
                               size_t outExeSize,
                               char *errBuf,
                               size_t errSize)
{
    if (origAppPath == NULL || outPatchedAppPath == NULL || outExePath == NULL ||
        outAppSize == 0 || outExeSize == 0) {
        ATXSetError(errBuf, errSize, "Invalid argument.");
        return -1;
    }

    char cleanOrig[ATX_MAX_PATH_LEN];
    snprintf(cleanOrig, sizeof(cleanOrig), "%s", origAppPath);
    size_t clen = strlen(cleanOrig);
    while (clen > 1 && cleanOrig[clen - 1] == '/') {
        cleanOrig[--clen] = '\0';
    }

    char absOrig[PATH_MAX];
    if (realpath(cleanOrig, absOrig) == NULL) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }

    if (clen > 4 && strcmp(absOrig + strlen(absOrig) - 4, ".app") == 0) {
        size_t baseLen = strlen(absOrig) - 4;
        if (baseLen + strlen(".10_9_patched.app") >= outAppSize) {
            ATXSetError(errBuf, errSize, "Patched app path too long.");
            return -1;
        }
        memcpy(outPatchedAppPath, absOrig, baseLen);
        strcpy(outPatchedAppPath + baseLen, ".10_9_patched.app");
    } else {
        int n = snprintf(outPatchedAppPath, outAppSize, "%s.10_9_patched.app", absOrig);
        if (n <= 0 || (size_t)n >= outAppSize) {
            ATXSetError(errBuf, errSize, "Patched app path too long.");
            return -1;
        }
    }

    char origPlist[ATX_MAX_PATH_LEN];
    char exeName[256];
    int n = snprintf(origPlist, sizeof(origPlist), "%s/Contents/Info.plist", absOrig);
    if (n <= 0 || (size_t)n >= sizeof(origPlist) ||
        !ATXExtractPlistExecutable(origPlist, exeName, sizeof(exeName))) {
        ATXSetError(errBuf, errSize, "Failed to read CFBundleExecutable from Info.plist.");
        return -1;
    }

    char patchedContents[ATX_MAX_PATH_LEN];
    char patchedMacOS[ATX_MAX_PATH_LEN];
    char patchedPlist[ATX_MAX_PATH_LEN];
    char origExe[ATX_MAX_PATH_LEN];
    char origContents[ATX_MAX_PATH_LEN];
    char origMacOS[ATX_MAX_PATH_LEN];

    snprintf(patchedContents, sizeof(patchedContents), "%s/Contents", outPatchedAppPath);
    snprintf(patchedMacOS, sizeof(patchedMacOS), "%s/Contents/MacOS", outPatchedAppPath);
    snprintf(patchedPlist, sizeof(patchedPlist), "%s/Contents/Info.plist", outPatchedAppPath);
    snprintf(origContents, sizeof(origContents), "%s/Contents", absOrig);
    snprintf(origMacOS, sizeof(origMacOS), "%s/Contents/MacOS", absOrig);
    snprintf(origExe, sizeof(origExe), "%s/Contents/MacOS/%s", absOrig, exeName);
    char realExeName[280];
    snprintf(realExeName, sizeof(realExeName), "%s.real", exeName);
    n = snprintf(outExePath, outExeSize, "%s/Contents/MacOS/%s", outPatchedAppPath, realExeName);
    if (n <= 0 || (size_t)n >= outExeSize) {
        ATXSetError(errBuf, errSize, "Patched executable path too long.");
        return -1;
    }

    if (ATXEnsureDir(outPatchedAppPath, errBuf, errSize) != 0 ||
        ATXEnsureDir(patchedContents, errBuf, errSize) != 0 ||
        ATXEnsureDir(patchedMacOS, errBuf, errSize) != 0) {
        return -1;
    }

    if (ATXCopyFile(origPlist, patchedPlist, errBuf, errSize) != 0) {
        return -1;
    }
    if (ATXPatchInfoPlistMinOS(patchedPlist, "10.9.0", errBuf, errSize) < 0) {
        return -1;
    }

    if (ATXCopyFile(origExe, outExePath, errBuf, errSize) != 0) {
        return -1;
    }

    DIR *cdir = opendir(origContents);
    if (cdir != NULL) {
        struct dirent *ent;
        while ((ent = readdir(cdir)) != NULL) {
            if (strcmp(ent->d_name, ".") == 0 ||
                strcmp(ent->d_name, "..") == 0 ||
                strcmp(ent->d_name, "MacOS") == 0 ||
                strcmp(ent->d_name, "Info.plist") == 0 ||
                strcmp(ent->d_name, "_CodeSignature") == 0) {
                continue;
            }
            char srcItem[ATX_MAX_PATH_LEN];
            char dstItem[ATX_MAX_PATH_LEN];
            snprintf(srcItem, sizeof(srcItem), "%s/%s", origContents, ent->d_name);
            snprintf(dstItem, sizeof(dstItem), "%s/%s", patchedContents, ent->d_name);
            if (ATXReplaceSymlink(srcItem, dstItem, errBuf, errSize) != 0) {
                closedir(cdir);
                return -1;
            }
        }
        closedir(cdir);
    }

    DIR *mdir = opendir(origMacOS);
    if (mdir != NULL) {
        struct dirent *ent;
        while ((ent = readdir(mdir)) != NULL) {
            if (strcmp(ent->d_name, ".") == 0 ||
                strcmp(ent->d_name, "..") == 0 ||
                strcmp(ent->d_name, exeName) == 0 ||
                strcmp(ent->d_name, realExeName) == 0) {
                continue;
            }
            char srcItem[ATX_MAX_PATH_LEN];
            char dstItem[ATX_MAX_PATH_LEN];
            snprintf(srcItem, sizeof(srcItem), "%s/%s", origMacOS, ent->d_name);
            snprintf(dstItem, sizeof(dstItem), "%s/%s", patchedMacOS, ent->d_name);
            if (ATXReplaceSymlink(srcItem, dstItem, errBuf, errSize) != 0) {
                closedir(mdir);
                return -1;
            }
        }
        closedir(mdir);
    }

    return 0;
}

static void ATXWriteSingleQuoted(FILE *fp, const char *str)
{
    fputc('\'', fp);
    for (const char *p = str; *p != '\0'; p++) {
        if (*p == '\'') {
            fputs("'\\''", fp);
        } else {
            fputc(*p, fp);
        }
    }
    fputc('\'', fp);
}

int ATXWriteAppLauncherWrapper(const char *patchedAppPath,
                               const char *dyldFwPath,
                               const char *dyldLibPath,
                               const char *dyldInsert,
                               bool flatNamespace,
                               const char *spoofOS,
                               char *errBuf,
                               size_t errSize)
{
    if (patchedAppPath == NULL || dyldFwPath == NULL || dyldLibPath == NULL || dyldInsert == NULL) {
        ATXSetError(errBuf, errSize, "Invalid argument.");
        return -1;
    }

    char plistPath[ATX_MAX_PATH_LEN];
    char exeName[256];
    int n = snprintf(plistPath, sizeof(plistPath), "%s/Contents/Info.plist", patchedAppPath);
    if (n <= 0 || (size_t)n >= sizeof(plistPath) ||
        !ATXExtractPlistExecutable(plistPath, exeName, sizeof(exeName))) {
        ATXSetError(errBuf, errSize, "Failed to read CFBundleExecutable from patched Info.plist.");
        return -1;
    }

    char wrapperPath[ATX_MAX_PATH_LEN];
    n = snprintf(wrapperPath, sizeof(wrapperPath), "%s/Contents/MacOS/%s", patchedAppPath, exeName);
    if (n <= 0 || (size_t)n >= sizeof(wrapperPath)) {
        ATXSetError(errBuf, errSize, "Wrapper path too long.");
        return -1;
    }

    FILE *fp = fopen(wrapperPath, "wb");
    if (fp == NULL) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }

    fputs("#!/bin/sh\n", fp);
    fputs("export DYLD_FRAMEWORK_PATH=", fp);
    ATXWriteSingleQuoted(fp, dyldFwPath);
    fputc('\n', fp);
    fputs("export DYLD_LIBRARY_PATH=", fp);
    ATXWriteSingleQuoted(fp, dyldLibPath);
    fputc('\n', fp);
    fputs("export DYLD_INSERT_LIBRARIES=", fp);
    ATXWriteSingleQuoted(fp, dyldInsert);
    fputc('\n', fp);
    if (flatNamespace) {
        fputs("export DYLD_FORCE_FLAT_NAMESPACE=1\n", fp);
    }
    if (spoofOS != NULL && spoofOS[0] != '\0') {
        fputs("export OSXFILLINS_SPOOF_OS=", fp);
        ATXWriteSingleQuoted(fp, spoofOS);
        fputc('\n', fp);
    }
    fputs("SELF_DIR=$(dirname \"$0\")\n", fp);
    fputs("exec \"$SELF_DIR/", fp);
    fputs(exeName, fp);
    fputs(".real\" \"$@\"\n", fp);

    if (ferror(fp) != 0 || fclose(fp) != 0) {
        ATXSetError(errBuf, errSize, "Failed to write launcher wrapper.");
        return -1;
    }
    if (chmod(wrapperPath, 0755) != 0) {
        ATXSetError(errBuf, errSize, strerror(errno));
        return -1;
    }
    return 0;
}
