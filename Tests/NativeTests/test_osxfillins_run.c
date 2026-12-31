#include "osxfillins_macho.h"

#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

/* Minimal synthetic Mach-O 64 writer for testing osxfillins-run end-to-end on Linux. */
typedef struct {
    uint32_t magic, cputype, cpusubtype, filetype, ncmds, sizeofcmds, flags, reserved;
} TestMH64;

typedef struct {
    uint32_t cmd, cmdsize, version, sdk;
} TestVM;

typedef struct {
    uint32_t cmd, cmdsize, name_offset, timestamp, current_version, compatibility_version;
} TestDylib;

typedef struct {
    uint32_t cmd, cmdsize, path_offset;
} TestRpath;

typedef struct {
    uint32_t cmd, cmdsize;
    char segname[16];
    uint64_t vmaddr, vmsize, fileoff, filesize;
    int32_t maxprot, initprot;
    uint32_t nsects, flags;
} TestSeg64;

typedef struct {
    char sectname[16];
    char segname[16];
    uint64_t addr, size;
    uint32_t offset, align, reloff, nreloc, flags, r1, r2, r3;
} TestSect64;

typedef struct {
    uint32_t cmd, cmdsize, symoff, nsyms, stroff, strsize;
} TestSymtab;

typedef struct {
    uint32_t n_strx;
    uint8_t n_type, n_sect;
    uint16_t n_desc;
    uint64_t n_value;
} TestNlist64;

static uint32_t BE32(uint32_t v)
{
    return ((v & 0xffU) << 24) | ((v & 0xff00U) << 8) |
           ((v & 0xff0000U) >> 8) | ((v & 0xff000000U) >> 24);
}

static size_t write_synthetic_macho64(uint8_t *buf, uint32_t minOS, bool includeRestrict)
{
    memset(buf, 0, 4096);
    uint8_t *p = buf + sizeof(TestMH64);
    uint32_t ncmds = 0;

    /* 1. LC_VERSION_MIN_MACOSX */
    TestVM vm = { 0x24, sizeof(TestVM), minOS, 0x000a0a00 };
    memcpy(p, &vm, sizeof(vm)); p += sizeof(vm); ncmds++;

    /* 2. LC_LOAD_DYLIB @rpath/libswiftCore.dylib */
    const char *swiftDylib = "@rpath/libswiftCore.dylib";
    uint32_t dlSize = (uint32_t)((sizeof(TestDylib) + strlen(swiftDylib) + 1 + 7) & ~7U);
    TestDylib dl = { 0x0c, dlSize, sizeof(TestDylib), 0, 0x00010000, 0x00010000 };
    memcpy(p, &dl, sizeof(dl));
    memcpy(p + sizeof(dl), swiftDylib, strlen(swiftDylib) + 1);
    p += dlSize; ncmds++;

    /* 3. LC_RPATH @executable_path/../Frameworks */
    const char *rpStr = "@executable_path/../Frameworks";
    uint32_t rpSize = (uint32_t)((sizeof(TestRpath) + strlen(rpStr) + 1 + 7) & ~7U);
    TestRpath rp = { 0x8000001cU, rpSize, sizeof(TestRpath) };
    memcpy(p, &rp, sizeof(rp));
    memcpy(p + sizeof(rp), rpStr, strlen(rpStr) + 1);
    p += rpSize; ncmds++;

    /* 4. LC_SEGMENT_64 __TEXT with __swift2_types section */
    TestSeg64 seg;
    memset(&seg, 0, sizeof(seg));
    seg.cmd = 0x19;
    seg.cmdsize = sizeof(TestSeg64) + sizeof(TestSect64);
    strncpy(seg.segname, "__TEXT", 16);
    seg.nsects = 1;
    memcpy(p, &seg, sizeof(seg)); p += sizeof(seg);
    TestSect64 sect;
    memset(&sect, 0, sizeof(sect));
    strncpy(sect.sectname, "__swift2_types", 16);
    strncpy(sect.segname, "__TEXT", 16);
    memcpy(p, &sect, sizeof(sect)); p += sizeof(sect);
    ncmds++;

    /* 5. Optional __RESTRICT,__restrict */
    if (includeRestrict) {
        TestSeg64 rseg;
        memset(&rseg, 0, sizeof(rseg));
        rseg.cmd = 0x19;
        rseg.cmdsize = sizeof(TestSeg64) + sizeof(TestSect64);
        strncpy(rseg.segname, "__RESTRICT", 16);
        rseg.nsects = 1;
        memcpy(p, &rseg, sizeof(rseg)); p += sizeof(rseg);
        TestSect64 rsect;
        memset(&rsect, 0, sizeof(rsect));
        strncpy(rsect.sectname, "__restrict", 16);
        strncpy(rsect.segname, "__RESTRICT", 16);
        memcpy(p, &rsect, sizeof(rsect)); p += sizeof(rsect);
        ncmds++;
    }

    /* 6. LC_CODE_SIGNATURE placeholder */
    uint32_t cs[4] = { 0x1d, 16, 0, 0 };
    memcpy(p, cs, sizeof(cs)); p += sizeof(cs); ncmds++;

    /* 7. LC_SYMTAB pointing to 2 undefined 10.10 symbols */
    uint32_t symOff = 1024;
    uint32_t strOff = 1280;
    const char *s1 = "_objc_readClassPair";
    const char *s2 = "_OBJC_CLASS_$_NSVisualEffectView";
    uint32_t strPos = 1; /* offset 0 is empty string */
    buf[strOff] = '\0';
    uint32_t off1 = strPos;
    strcpy((char *)buf + strOff + strPos, s1);
    strPos += (uint32_t)strlen(s1) + 1;
    uint32_t off2 = strPos;
    strcpy((char *)buf + strOff + strPos, s2);
    strPos += (uint32_t)strlen(s2) + 1;

    TestNlist64 syms[2];
    memset(syms, 0, sizeof(syms));
    syms[0].n_strx = off1;
    syms[0].n_type = 0x01; /* N_EXT | N_UNDF */
    syms[1].n_strx = off2;
    syms[1].n_type = 0x01;
    memcpy(buf + symOff, syms, sizeof(syms));

    TestSymtab st = { 0x02, sizeof(TestSymtab), symOff, 2, strOff, strPos };
    memcpy(p, &st, sizeof(st)); p += sizeof(st); ncmds++;

    TestMH64 mh = { 0xfeedfacfU, 0x01000007U, 3, 2, ncmds, (uint32_t)(p - (buf + sizeof(TestMH64))), 0, 0 };
    memcpy(buf, &mh, sizeof(mh));
    return 2048;
}

int main(int argc, char *argv[])
{
    const char *binTool = (argc > 1) ? argv[1] : "./build/native/osxfillins-run";
    printf("Running osxfillins-run Mach-O integration tests...\n");

    char tmpDir[] = "/tmp/osxfillins_test_XXXXXX";
    assert(mkdtemp(tmpDir) != NULL);

    /* Create fake .app bundle */
    char appPath[512], contentsPath[512], macosPath[512], plistPath[512], exePath[512], fatPath[512];
    snprintf(appPath, sizeof(appPath), "%s/Demo.app", tmpDir);
    snprintf(contentsPath, sizeof(contentsPath), "%s/Contents", appPath);
    snprintf(macosPath, sizeof(macosPath), "%s/MacOS", contentsPath);
    snprintf(plistPath, sizeof(plistPath), "%s/Info.plist", contentsPath);
    snprintf(exePath, sizeof(exePath), "%s/Demo", macosPath);
    snprintf(fatPath, sizeof(fatPath), "%s/DemoFat", tmpDir);

    assert(mkdir(appPath, 0755) == 0);
    assert(mkdir(contentsPath, 0755) == 0);
    assert(mkdir(macosPath, 0755) == 0);

    FILE *pf = fopen(plistPath, "wb");
    assert(pf != NULL);
    fprintf(pf, "<?xml version=\"1.0\"?><plist><dict><key>CFBundleExecutable</key><string>Demo</string><key>LSMinimumSystemVersion</key><string>10.10</string></dict></plist>\n");
    fclose(pf);

    uint8_t machoBuf[4096];
    size_t machoSize = write_synthetic_macho64(machoBuf, 0x000a0a00, true);
    FILE *ef = fopen(exePath, "wb");
    assert(ef != NULL);
    assert(fwrite(machoBuf, 1, machoSize, ef) == machoSize);
    fclose(ef);
    chmod(exePath, 0755);

    /* 1. Resolve .app bundle */
    char resolved[1024];
    assert(ATXResolveExecutablePath(appPath, resolved, sizeof(resolved)) == 0);
    assert(strcmp(resolved, exePath) == 0);

    /* 2. Inspect Mach-O 64 */
    ATXMachOInfo info;
    char err[256] = { 0 };
    assert(ATXInspectMachO(exePath, &info, err, sizeof(err)) == 0);
    assert(info.isValidMachO && !info.isFat && info.hasX86_64);
    assert(info.hasMinOS && info.minOS.major == 10 && info.minOS.minor == 10 && info.minOS.patch == 0);
    assert(info.isSwiftBinary && info.hasSwiftRpath && info.hasRestrictSection && info.hasCodeSignature);
    assert(info.missingSymbolCount == 2);

    /* 3. Inspect Universal/Fat Mach-O */
    uint8_t fatBuf[8192];
    memset(fatBuf, 0, sizeof(fatBuf));
    uint32_t fatHdr[2] = { 0xbebafecaU, BE32(1) }; /* FAT_CIGAM */
    uint32_t fatArch[5] = { BE32(0x01000007U), BE32(3), BE32(4096), BE32((uint32_t)machoSize), BE32(12) };
    memcpy(fatBuf, fatHdr, sizeof(fatHdr));
    memcpy(fatBuf + sizeof(fatHdr), fatArch, sizeof(fatArch));
    memcpy(fatBuf + 4096, machoBuf, machoSize);
    FILE *ff = fopen(fatPath, "wb");
    assert(ff != NULL);
    assert(fwrite(fatBuf, 1, 4096 + machoSize, ff) == 4096 + machoSize);
    fclose(ff);

    assert(ATXInspectMachO(fatPath, &info, err, sizeof(err)) == 0);
    assert(info.isValidMachO && info.isFat && info.hasX86_64 && info.isSwiftBinary);
    assert(info.missingSymbolCount == 2);

    /* 4. Patch min OS 10.10.0 -> 10.9.0 on copy */
    char copyPath[512];
    snprintf(copyPath, sizeof(copyPath), "%s/DemoPatched", tmpDir);
    assert(ATXCopyFile(exePath, copyPath, err, sizeof(err)) == 0);
    bool sigInvalid = false;
    assert(ATXPatchMinOSVersion(copyPath, 10, 9, 0, &sigInvalid, err, sizeof(err)) == 1);
    assert(sigInvalid == true);
    assert(ATXInspectMachO(copyPath, &info, err, sizeof(err)) == 0);
    assert(info.minOS.major == 10 && info.minOS.minor == 9 && info.minOS.patch == 0);
    /* Re-patching should return 0 (already <= 10.9.0) */
    assert(ATXPatchMinOSVersion(copyPath, 10, 9, 0, &sigInvalid, err, sizeof(err)) == 0);

    /* 4a. Strip embedded LC_CODE_SIGNATURE */
    assert(info.hasCodeSignature == true);
    assert(ATXStripCodeSignature(copyPath, err, sizeof(err)) == 1);
    assert(ATXInspectMachO(copyPath, &info, err, sizeof(err)) == 0);
    assert(info.hasCodeSignature == false);
    assert(info.missingSymbolCount == 2);
    assert(info.minOS.major == 10 && info.minOS.minor == 9 && info.minOS.patch == 0);
    /* Re-stripping should return 0 (already unsigned) */
    assert(ATXStripCodeSignature(copyPath, err, sizeof(err)) == 0);

    /* 4b. Shadow patched .app bundle lowers Info.plist LSMinimumSystemVersion */
    char patchedApp[1024], patchedExe[1024];
    assert(ATXPreparePatchedAppBundle(appPath, patchedApp, sizeof(patchedApp),
                                      patchedExe, sizeof(patchedExe),
                                      err, sizeof(err)) == 0);
    char patchedPlist[1024];
    snprintf(patchedPlist, sizeof(patchedPlist), "%s/Contents/Info.plist", patchedApp);
    FILE *pp = fopen(patchedPlist, "rb");
    assert(pp != NULL);
    char pbuf[1024];
    size_t pn = fread(pbuf, 1, sizeof(pbuf) - 1, pp);
    fclose(pp);
    pbuf[pn] = '\0';
    assert(strstr(pbuf, "<string>10.9.0</string>") != NULL);
    assert(ATXPatchInfoPlistMinOS(patchedPlist, "10.9.0", err, sizeof(err)) == 0);

    /* 4c. Self-launching wrapper at Contents/MacOS/Demo execs Demo.real */
    assert(ATXInspectMachO(patchedExe, &info, err, sizeof(err)) == 0);
    assert(ATXWriteAppLauncherWrapper(patchedApp, "/tmp/shims/Frameworks",
                                      "/tmp/shims/lib:/tmp/build/lib",
                                      "/tmp/build/lib/libOSXFillins.dylib",
                                      false, "10.10.0", err, sizeof(err)) == 0);
    char wrapperPath[1024];
    snprintf(wrapperPath, sizeof(wrapperPath), "%s/Contents/MacOS/Demo", patchedApp);
    assert(access(wrapperPath, X_OK) == 0);
    FILE *wf = fopen(wrapperPath, "rb");
    assert(wf != NULL);
    char wbuf[1024];
    size_t wn = fread(wbuf, 1, sizeof(wbuf) - 1, wf);
    fclose(wf);
    wbuf[wn] = '\0';
    assert(strstr(wbuf, "DYLD_FRAMEWORK_PATH=") != NULL);
    assert(strstr(wbuf, "Demo.real") != NULL);

    /* 5. CLI smoke test (--inspect and --dry-run) */
    char cmd[1024];
    snprintf(cmd, sizeof(cmd), "%s --dry-run --spoof-os 10.10.0 %s > %s/out.txt 2> %s/err.txt",
             binTool, appPath, tmpDir, tmpDir);
    assert(system(cmd) == 0);

    /* Cleanup */
    char rmCmd[256];
    snprintf(rmCmd, sizeof(rmCmd), "rm -rf %s", tmpDir);
    (void)system(rmCmd);

    printf("PASS: all osxfillins-run Mach-O & CLI tests succeeded.\n");
    return 0;
}
