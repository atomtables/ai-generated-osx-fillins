/*
 * YosemiteCLI — Real-world OS X 10.10-only C command-line utility.
 *
 * Inspects a temporary workspace using POSIX *at APIs, dispatches QoS-tagged
 * cancellable GCD blocks, generates cryptographic random bytes, manages
 * extended attribute intent flags, records nested os_activity spans, performs
 * SIMD matrix inversion, and queries CoreFoundation / LaunchServices /
 * CoreText / CoreGraphics / ImageIO / Security APIs introduced in OS X 10.10.
 *
 * Compiled strictly against MacOSX10.10.sdk (-mmacosx-version-min=10.10).
 */

#include <CommonCrypto/CommonCryptor.h>
#include <CommonCrypto/CommonRandom.h>
#include <Availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreServices/CoreServices.h>
#include <CoreText/CoreText.h>
#include <ImageIO/ImageIO.h>
#include <Security/Security.h>
#include <dispatch/dispatch.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <os/activity.h>
#include <os/trace.h>
#include <pthread.h>
#include <pthread/qos.h>
#include <simd/simd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
#include <xattr_flags.h>

#define CHECK(cond, msg) do { \
    if (!(cond)) { \
        fprintf(stderr, "FAIL: %s (line %d)\n", (msg), __LINE__); \
        return 1; \
    } \
} while (0)

static int test_posix_at_workspace(void)
{
    char tmpl[] = "/tmp/yosemite_cli_XXXXXX";
    CHECK(mkdtemp(tmpl) != NULL, "mkdtemp failed");

    int root_fd = open(tmpl, O_RDONLY | O_DIRECTORY);
    CHECK(root_fd >= 0, "open workspace dir failed");

    CHECK(mkdirat(root_fd, "sub", 0755) == 0, "mkdirat failed");

    int fd = openat(root_fd, "sub/hello.txt", O_CREAT | O_RDWR | O_TRUNC, 0644);
    CHECK(fd >= 0, "openat create failed");
    const char *payload = "Hello from Yosemite 10.10!\n";
    CHECK(write(fd, payload, strlen(payload)) == (ssize_t)strlen(payload), "write failed");
    close(fd);

    struct stat st;
    CHECK(fstatat(root_fd, "sub/hello.txt", &st, 0) == 0, "fstatat failed");
    CHECK((size_t)st.st_size == strlen(payload), "unexpected file size");
    CHECK(faccessat(root_fd, "sub/hello.txt", R_OK | W_OK, 0) == 0, "faccessat failed");

    CHECK(symlinkat("sub/hello.txt", root_fd, "link.txt") == 0, "symlinkat failed");
    char linkbuf[128] = { 0 };
    ssize_t linklen = readlinkat(root_fd, "link.txt", linkbuf, sizeof(linkbuf) - 1);
    CHECK(linklen > 0 && strcmp(linkbuf, "sub/hello.txt") == 0, "readlinkat mismatch");

    CHECK(renameat(root_fd, "sub/hello.txt", root_fd, "sub/moved.txt") == 0, "renameat failed");

    int sub_fd = openat(root_fd, "sub", O_RDONLY | O_DIRECTORY);
    CHECK(sub_fd >= 0, "openat sub dir failed");
    DIR *dir = fdopendir(sub_fd);
    CHECK(dir != NULL, "fdopendir failed");
    int saw_moved = 0;
    struct dirent *ent;
    while ((ent = readdir(dir)) != NULL) {
        if (strcmp(ent->d_name, "moved.txt") == 0) {
            saw_moved = 1;
        }
    }
    closedir(dir);
    CHECK(saw_moved, "moved.txt not found via fdopendir");

    CHECK(unlinkat(root_fd, "link.txt", 0) == 0, "unlinkat symlink failed");
    CHECK(unlinkat(root_fd, "sub/moved.txt", 0) == 0, "unlinkat file failed");
    CHECK(unlinkat(root_fd, "sub", AT_REMOVEDIR) == 0, "unlinkat dir failed");
    close(root_fd);
    CHECK(rmdir(tmpl) == 0, "rmdir workspace failed");
    printf("  [OK] POSIX *at workspace operations\n");
    return 0;
}

static int test_qos_and_dispatch_blocks(void)
{
    CHECK(pthread_set_qos_class_self_np(QOS_CLASS_USER_INITIATED, 0) == 0,
          "pthread_set_qos_class_self_np failed");
    CHECK(qos_class_self() == QOS_CLASS_USER_INITIATED, "qos_class_self mismatch");

    pthread_override_t ov = pthread_override_qos_class_start_np(pthread_self(),
                                                                QOS_CLASS_UTILITY,
                                                                -2);
    CHECK(ov != NULL, "pthread_override_qos_class_start_np failed");
    CHECK(qos_class_self() == QOS_CLASS_UTILITY, "override qos_class_self mismatch");
    CHECK(pthread_override_qos_class_end_np(ov) == 0, "pthread_override_qos_class_end_np failed");
    CHECK(qos_class_self() == QOS_CLASS_USER_INITIATED, "restored qos_class_self mismatch");

    dispatch_queue_attr_t attr = dispatch_queue_attr_make_with_qos_class(
        DISPATCH_QUEUE_SERIAL, QOS_CLASS_UTILITY, 0);
    dispatch_queue_t q = dispatch_queue_create("com.example.yosemite.worker", attr);
    CHECK(q != NULL, "dispatch_queue_create failed");

    __block int ran = 0;
    __block int notified = 0;
    dispatch_block_t work = dispatch_block_create(DISPATCH_BLOCK_INHERIT_QOS_CLASS, ^{
        ran = 1;
    });
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    dispatch_block_notify(work, q, ^{
        notified = 1;
        dispatch_semaphore_signal(done);
    });
    dispatch_async(q, work);
    CHECK(dispatch_block_wait(work, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0,
          "dispatch_block_wait timed out");
    CHECK(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0,
          "dispatch_block_notify timed out");
    CHECK(ran == 1 && notified == 1, "dispatch block did not run/notify");

    dispatch_block_t cancelled = dispatch_block_create(0, ^{
        ran = 99;
    });
    dispatch_block_cancel(cancelled);
    CHECK(dispatch_block_testcancel(cancelled) != 0, "dispatch_block_testcancel should be nonzero");
    dispatch_sync(q, cancelled);
    CHECK(ran == 1, "cancelled dispatch block executed");

    CHECK(pthread_set_qos_class_self_np(QOS_CLASS_DEFAULT, 0) == 0,
          "restore default QoS failed");
    printf("  [OK] QoS & cancellable dispatch blocks\n");
    return 0;
}

static int test_crypto_xattr_activity_simd(void)
{
    uint8_t a[32] = { 0 };
    uint8_t b[32] = { 0 };
    CHECK(CCRandomGenerateBytes(a, sizeof(a)) == kCCSuccess, "CCRandomGenerateBytes #1 failed");
    CHECK(CCRandomGenerateBytes(b, sizeof(b)) == kCCSuccess, "CCRandomGenerateBytes #2 failed");
    CHECK(memcmp(a, b, sizeof(a)) != 0, "random buffers unexpectedly equal");

    char *tagged = xattr_name_with_flags("com.example.note",
                                         XATTR_FLAG_NO_EXPORT | XATTR_FLAG_SYNCABLE);
    CHECK(tagged != NULL, "xattr_name_with_flags failed");
    xattr_flags_t flags = xattr_flags_from_name(tagged);
    CHECK((flags & XATTR_FLAG_NO_EXPORT) && (flags & XATTR_FLAG_SYNCABLE),
          "xattr_flags_from_name mismatch");
    char *plain = xattr_name_without_flags(tagged);
    CHECK(plain != NULL && strcmp(plain, "com.example.note") == 0,
          "xattr_name_without_flags mismatch");
    CHECK(xattr_preserve_for_intent("com.apple.quarantine", XATTR_OPERATION_INTENT_COPY) != 0,
          "quarantine copy intent unexpected");
    free(tagged);
    free(plain);

    os_activity_t outer = os_activity_start("yosemite-cli-outer", OS_ACTIVITY_FLAG_DEFAULT);
    os_activity_t inner = os_activity_start("yosemite-cli-inner", OS_ACTIVITY_FLAG_DEFAULT);
    (void)os_trace_debug_enabled();
    os_activity_end(inner);
    os_activity_end(outer);

    matrix_float4x4 m = { .columns = {
        { 2.0f, 0.0f, 0.0f, 0.0f },
        { 0.0f, 3.0f, 0.0f, 0.0f },
        { 0.0f, 0.0f, 4.0f, 0.0f },
        { 1.0f, 2.0f, 3.0f, 1.0f }
    }};
    matrix_float4x4 inv = matrix_invert(m);
    matrix_float4x4 prod = matrix_multiply(m, inv);
    for (int c = 0; c < 4; c++) {
        for (int r = 0; r < 4; r++) {
            float exp_v = (r == c) ? 1.0f : 0.0f;
            CHECK(fabsf(prod.columns[c][r] - exp_v) < 1e-4f, "matrix_invert verification failed");
        }
    }
    printf("  [OK] CommonRandom, xattr flags, os_activity, SIMD matrix invert\n");
    return 0;
}

static int test_corefoundation_frameworks(void)
{
    CHECK(UTTypeIsDynamic(CFSTR("dyn.example")), "UTTypeIsDynamic should be true");
    CHECK(!UTTypeIsDynamic(kUTTypeJSON), "kUTTypeJSON should not be dynamic");
    CHECK(CFStringCompare(kUTTypeJSON, CFSTR("public.json"), 0) == kCFCompareEqualTo,
          "kUTTypeJSON value mismatch");
    CHECK(CFStringCompare(kUTTypePropertyList, CFSTR("com.apple.property-list"), 0) == kCFCompareEqualTo,
          "kUTTypePropertyList value mismatch");
    CHECK(UTTypeIsDeclared(kUTTypeJSON) || UTTypeIsDeclared(kUTTypePlainText),
          "UTTypeIsDeclared returned false for built-in types");

    CFArrayRef exts = UTTypeCopyAllTagsWithClass(kUTTypeJSON, kUTTagClassFilenameExtension);
    if (exts != NULL) {
        CFRelease(exts);
    }

    CFURLRef fileURL = CFURLCreateWithFileSystemPath(
        kCFAllocatorDefault, CFSTR("/tmp/sample.txt"), kCFURLPOSIXPathStyle, false);
    if (fileURL != NULL) {
        CFErrorRef lsErr = NULL;
        CFURLRef appURL = LSCopyDefaultApplicationURLForURL(fileURL, kLSRolesViewer, &lsErr);
        if (appURL != NULL) CFRelease(appURL);
        if (lsErr != NULL) CFRelease(lsErr);
        CFRelease(fileURL);
    }

    CFStringRef rubyText[kCTRubyPositionCount] = { CFSTR("yo"), NULL, NULL, NULL };
    CTRubyAnnotationRef ruby = CTRubyAnnotationCreate(
        kCTRubyAlignmentCenter, kCTRubyOverhangAuto, 0.5, rubyText);
    CHECK(ruby != NULL, "CTRubyAnnotationCreate failed");
    CHECK(CTRubyAnnotationGetAlignment(ruby) == kCTRubyAlignmentCenter,
          "CTRubyAnnotationGetAlignment mismatch");
    CFStringRef before = CTRubyAnnotationGetTextForPosition(ruby, kCTRubyPositionBefore);
    CHECK(before != NULL && CFStringCompare(before, CFSTR("yo"), 0) == kCFCompareEqualTo,
          "CTRubyAnnotationGetTextForPosition mismatch");
    CFRelease(ruby);

    /* Ensure ImageIO 10.10 constants link cleanly */
    CHECK(kCGImageDestinationImageMaxPixelSize != NULL, "kCGImageDestinationImageMaxPixelSize null");
    CHECK(kCGImagePropertyAPNGLoopCount != NULL, "kCGImagePropertyAPNGLoopCount null");

    CFErrorRef secErr = NULL;
    SecAccessControlRef ac = SecAccessControlCreateWithFlags(
        kCFAllocatorDefault,
        kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
        kSecAccessControlUserPresence,
        &secErr);
    CHECK(ac != NULL, "SecAccessControlCreateWithFlags failed");
    CHECK(CFGetTypeID(ac) == SecAccessControlGetTypeID(), "SecAccessControlGetTypeID mismatch");
    CFRelease(ac);
    if (secErr != NULL) CFRelease(secErr);

    printf("  [OK] CoreServices/UTI/LS, CoreText ruby, ImageIO, Security access control\n");
    return 0;
}

int main(void)
{
    printf("YosemiteCLI (OS X 10.10-only C app) starting...\n");
    if (test_posix_at_workspace() != 0) return 1;
    if (test_qos_and_dispatch_blocks() != 0) return 1;
    if (test_crypto_xattr_activity_simd() != 0) return 1;
    if (test_corefoundation_frameworks() != 0) return 1;
    printf("YosemiteCLI: ALL CHECKS PASSED\n");
    return 0;
}
