#include "ATCommonCryptoAndXattrCompatibility.h"
#include "ATMachOSwapAndSimdCompatibility.h"
#include "ATPosixAtCompatibility.h"
#include "ATQoSCompatibility.h"
#include "ATRuntimeSupport.h"
#include "ATSwiftCompilerRT.h"
#include "ATTraceActivityCompatibility.h"

#include <assert.h>
#include <errno.h>
#include <math.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int gTestsRun = 0;

#define RUN_TEST(fn) do { \
    printf("  [TEST] %s ... ", #fn); \
    fn(); \
    gTestsRun++; \
    printf("OK\n"); \
} while (0)

static void test_os_version_parsing(void)
{
    long maj = 0, min = 0, pat = 0;
    assert(ATParseOSVersionString("10.9.5", &maj, &min, &pat));
    assert(maj == 10 && min == 9 && pat == 5);
    assert(ATParseOSVersionString("10.10", &maj, &min, &pat));
    assert(maj == 10 && min == 10 && pat == 0);
    assert(ATParseOSVersionString(" 10.10.3 ", &maj, &min, &pat));
    assert(maj == 10 && min == 10 && pat == 3);
    assert(!ATParseOSVersionString("", &maj, &min, &pat));
    assert(!ATParseOSVersionString("abc", &maj, &min, &pat));
    assert(!ATParseOSVersionString("10.9.x", &maj, &min, &pat));

    assert(ATIsOSVersionAtLeast(10, 10, 0, 10, 9, 5));
    assert(ATIsOSVersionAtLeast(10, 9, 5, 10, 9, 5));
    assert(!ATIsOSVersionAtLeast(10, 9, 4, 10, 9, 5));
    assert(!ATIsOSVersionAtLeast(10, 9, 5, 10, 10, 0));
}

static void test_swift_compiler_rt_spoofing(void)
{
    setenv("OSXFILLINS_SPOOF_OS", "10.10.3", 1);
    assert(__isOSVersionAtLeast(10, 10, 0) == 1);
    assert(__isOSVersionAtLeast(10, 10, 3) == 1);
    assert(__isOSVersionAtLeast(10, 10, 4) == 0);
    assert(__isPlatformVersionAtLeast(1, 10, 10, 2) == 1);
    assert(__isPlatformVersionAtLeast(2, 10, 10, 2) == 0);
    unsetenv("OSXFILLINS_SPOOF_OS");

    assert(__isOSVersionAtLeast(10, 9, 0) == 1);
    assert(__isOSVersionAtLeast(10, 10, 0) == 0);
}

static void test_qos_validation_and_overrides(void)
{
    assert(ATQoSIsValidClass(QOS_CLASS_USER_INTERACTIVE));
    assert(ATQoSIsValidClass(QOS_CLASS_USER_INITIATED));
    assert(ATQoSIsValidClass(QOS_CLASS_DEFAULT));
    assert(ATQoSIsValidClass(QOS_CLASS_UTILITY));
    assert(ATQoSIsValidClass(QOS_CLASS_BACKGROUND));
    assert(!ATQoSIsValidClass(QOS_CLASS_UNSPECIFIED));
    assert(!ATQoSIsValidClass((qos_class_t)0x99));

    assert(ATQoSIsValidRelativePriority(0));
    assert(ATQoSIsValidRelativePriority(-15));
    assert(!ATQoSIsValidRelativePriority(-16));
    assert(!ATQoSIsValidRelativePriority(1));

    assert(ATQoSClassRank(QOS_CLASS_USER_INTERACTIVE) > ATQoSClassRank(QOS_CLASS_BACKGROUND));
    assert(ATDispatchMapQoSToGlobalPriority(QOS_CLASS_USER_INTERACTIVE) == 2);
    assert(ATDispatchMapQoSToGlobalPriority(QOS_CLASS_DEFAULT) == 0);
    assert(ATDispatchMapQoSToGlobalPriority(QOS_CLASS_UTILITY) == -2);
    assert(ATDispatchMapQoSToGlobalPriority(QOS_CLASS_BACKGROUND) == INT16_MIN);
    assert(ATDispatchMapGlobalPriorityToQoS(2) == QOS_CLASS_USER_INITIATED);
    assert(ATDispatchMapGlobalPriorityToQoS(-2) == QOS_CLASS_UTILITY);

    assert(pthread_set_qos_class_self_np((qos_class_t)0x99, 0) == EINVAL);
    assert(pthread_set_qos_class_self_np(QOS_CLASS_UTILITY, -20) == EINVAL);
    assert(pthread_set_qos_class_self_np(QOS_CLASS_BACKGROUND, -5) == 0);
    assert(qos_class_self() == QOS_CLASS_BACKGROUND);

    pthread_override_t ov = pthread_override_qos_class_start_np(pthread_self(),
                                                                QOS_CLASS_USER_INITIATED,
                                                                0);
    assert(ov != NULL);
    assert(qos_class_self() == QOS_CLASS_USER_INITIATED);
    assert(pthread_override_qos_class_end_np(ov) == 0);
    assert(qos_class_self() == QOS_CLASS_BACKGROUND);

    assert(pthread_set_qos_class_self_np(QOS_CLASS_DEFAULT, 0) == 0);
}

static void test_posix_at_path_join(void)
{
    char out[64];
    assert(ATJoinAtPath("/tmp/dir", "file.txt", out, sizeof(out)) == 0);
    assert(strcmp(out, "/tmp/dir/file.txt") == 0);
    assert(ATJoinAtPath("/tmp/dir/", "file.txt", out, sizeof(out)) == 0);
    assert(strcmp(out, "/tmp/dir/file.txt") == 0);
    assert(ATJoinAtPath("/tmp/dir", "/etc/hosts", out, sizeof(out)) == 0);
    assert(strcmp(out, "/etc/hosts") == 0);
    assert(ATJoinAtPath("/tmp", "", out, sizeof(out)) == -1 && errno == ENOENT);
    char tiny[8];
    assert(ATJoinAtPath("/tmp/very/long/dir", "file.txt", tiny, sizeof(tiny)) == -1 &&
           errno == ENAMETOOLONG);
}

static void test_cc_random_generate_bytes(void)
{
    uint8_t a[32] = { 0 };
    uint8_t b[32] = { 0 };
    assert(CCRandomGenerateBytes(a, 0) == kCCSuccess);
    assert(CCRandomGenerateBytes(NULL, 16) == kCCParamError);
    assert(CCRandomGenerateBytes(a, sizeof(a)) == kCCSuccess);
    assert(CCRandomGenerateBytes(b, sizeof(b)) == kCCSuccess);
    assert(memcmp(a, b, sizeof(a)) != 0);
}

static void test_xattr_flags(void)
{
    char *tagged = xattr_name_with_flags("com.example.meta", XATTR_FLAG_NO_EXPORT | XATTR_FLAG_SYNCABLE);
    assert(tagged != NULL && strcmp(tagged, "com.example.meta#NS") == 0);
    assert(xattr_flags_from_name(tagged) == (XATTR_FLAG_NO_EXPORT | XATTR_FLAG_SYNCABLE));

    char *stripped = xattr_name_without_flags(tagged);
    assert(stripped != NULL && strcmp(stripped, "com.example.meta") == 0);
    free(tagged);
    free(stripped);

    /* Built-in Apple EA table defaults */
    assert(xattr_preserve_for_intent("com.apple.quarantine", XATTR_OPERATION_INTENT_SAVE) == 0);
    assert(xattr_preserve_for_intent("com.apple.quarantine", XATTR_OPERATION_INTENT_COPY) == 1);
    assert(xattr_preserve_for_intent("com.apple.decmpfs", XATTR_OPERATION_INTENT_COPY) == 0);
    assert(xattr_preserve_for_intent("com.apple.metadata:kMDItemWhereFroms", XATTR_OPERATION_INTENT_SHARE) == 0);
    assert(xattr_preserve_for_intent("com.apple.TextEncoding", XATTR_OPERATION_INTENT_SYNC) == 1);
}

static void test_os_activity_stack(void)
{
    os_activity_t ids[4];
    unsigned int count = 4;
    assert(os_activity_get_active(ids, &count) == 0 && count == 0);

    os_activity_t a1 = _os_activity_start(NULL, "outer", OS_ACTIVITY_FLAG_DEFAULT);
    os_activity_t a2 = _os_activity_start(NULL, "inner", OS_ACTIVITY_FLAG_DEFAULT);
    count = 4;
    assert(os_activity_get_active(ids, &count) == 2 && count == 2);
    assert(ids[0] == a2 && ids[1] == a1);

    os_activity_end(a2);
    count = 4;
    assert(os_activity_get_active(ids, &count) == 1 && count == 1 && ids[0] == a1);

    os_activity_end(a1);
    count = 4;
    assert(os_activity_get_active(ids, &count) == 0 && count == 0);
    assert(!os_trace_debug_enabled());
}

static void test_macho_swap_and_getsect(void)
{
    struct version_min_command vm = { 0x24, 16, 0x000a0a00, 0x000a0a00 };
    struct version_min_command orig = vm;
    swap_version_min_command(&vm, NX_BigEndian);
    assert(vm.cmd == 0x24000000U);
    assert(vm.version == 0x000a0a00U);
    swap_version_min_command(&vm, NX_LittleEndian);
    assert(memcmp(&vm, &orig, sizeof(vm)) == 0);

    /* Synthetic Mach-O 64 header with one LC_SEGMENT_64 and one section_64 */
    uint8_t buf[sizeof(struct mach_header_64) + sizeof(struct segment_command_64) + sizeof(struct section_64)];
    memset(buf, 0, sizeof(buf));
    struct mach_header_64 *mh = (struct mach_header_64 *)buf;
    mh->magic = 0xfeedfacfU;
    mh->ncmds = 1;
    mh->sizeofcmds = sizeof(struct segment_command_64) + sizeof(struct section_64);
    struct segment_command_64 *seg = (struct segment_command_64 *)(mh + 1);
    seg->cmd = 0x19;
    seg->cmdsize = sizeof(struct segment_command_64) + sizeof(struct section_64);
    strncpy(seg->segname, "__TEXT", 16);
    seg->nsects = 1;
    struct section_64 *sect = (struct section_64 *)(seg + 1);
    strncpy(sect->sectname, "__swift2_types", 16);
    strncpy(sect->segname, "__TEXT", 16);
    sect->size = 42;

    const struct section_64 *found = getsectbynamefromheaderwithswap_64(mh, "__TEXT", "__swift2_types", 0);
    assert(found != NULL && found->size == 42);
    assert(getsectbynamefromheaderwithswap_64(mh, "__TEXT", "__missing", 0) == NULL);
}

static void test_simd_math_and_matrix_inversion(void)
{
    at_float4 f = { 0.0f, (float)(M_PI / 2.0), (float)M_PI, 0.0f };
    at_float4 sf = __sin_f4(f);
    at_float4 cf = __cos_f4(f);
    assert(fabsf(sf[0]) < 1e-5f && fabsf(sf[1] - 1.0f) < 1e-5f);
    assert(fabsf(cf[0] - 1.0f) < 1e-5f && fabsf(cf[2] + 1.0f) < 1e-5f);

    at_matrix_double2x2 m2 = {{ { 4.0, 2.0 }, { 7.0, 6.0 } }};
    at_matrix_double2x2 inv2 = __invert_d2(m2);
    assert(fabs(inv2.columns[0][0] - 0.6) < 1e-9);
    assert(fabs(inv2.columns[1][0] - (-0.7)) < 1e-9);

    at_matrix_float4x4 id4 = __invert_f4(matrix_identity_float4x4);
    for (int c = 0; c < 4; c++) {
        for (int r = 0; r < 4; r++) {
            float expected = (r == c) ? 1.0f : 0.0f;
            assert(fabsf(id4.columns[c][r] - expected) < 1e-6f);
        }
    }
}

int main(void)
{
    printf("Running OSXFillins native System & SwiftSupport unit tests...\n");
    RUN_TEST(test_os_version_parsing);
    RUN_TEST(test_swift_compiler_rt_spoofing);
    RUN_TEST(test_qos_validation_and_overrides);
    RUN_TEST(test_posix_at_path_join);
    RUN_TEST(test_cc_random_generate_bytes);
    RUN_TEST(test_xattr_flags);
    RUN_TEST(test_os_activity_stack);
    RUN_TEST(test_macho_swap_and_getsect);
    RUN_TEST(test_simd_math_and_matrix_inversion);
    printf("PASS: %d/%d native system tests succeeded.\n", gTestsRun, gTestsRun);
    return 0;
}
