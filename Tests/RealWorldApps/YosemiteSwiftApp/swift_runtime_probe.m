/*
 * swift_runtime_probe.m — Cross-compiled strictly against MacOSX10.10.sdk
 * (-mmacosx-version-min=10.10 -Wl,-rpath,@executable_path/../Frameworks) to
 * simulate the exact Mach-O load-command and two-level namespace symbol surface
 * of an OS X 10.10 Swift 1.2/2.0 Cocoa binary on Linux CI where swiftc is not
 * available.
 *
 * Includes:
 *   - __TEXT,__swift2_types metadata section
 *   - LC_RPATH @executable_path/../Frameworks
 *   - libobjc 10.10 symbols: objc_readClassPair, object_isClass
 *   - libSystem 10.10 symbols: QoS, dispatch_block_*, os_activity
 *   - libc++.1.dylib 10.10 __time_get_c_storage symbols
 *   - CoreServices / Security / Foundation / AppKit / LocalAuthentication
 */

#import <Cocoa/Cocoa.h>
#import <CoreServices/CoreServices.h>
#import <LocalAuthentication/LocalAuthentication.h>
#import <Security/Security.h>
#import <dispatch/dispatch.h>
#import <objc/runtime.h>
#import <os/activity.h>
#import <pthread/qos.h>
#import <stdint.h>
#import <stdio.h>

__attribute__((used, section("__TEXT,__swift2_types")))
static const uint32_t kSwift2TypeMetadataMarker[4] = { 0x53574946U, 0x31303130U, 1U, 0U };

extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE3__XEvE1s[];
extern const uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE3__XEvE1s;
/* SPI imported directly by libswiftCore.dylib from OS X 10.10 libobjc.A.dylib */
extern Class objc_readClassPair(Class cls, const void *info);

int main(void)
{
    @autoreleasepool {
        (void)kSwift2TypeMetadataMarker[0];
        Class cls = objc_readClassPair([NSObject class], NULL);
        (void)cls;
        BOOL isCls = object_isClass([NSVisualEffectView class]);
        qos_class_t qc = qos_class_self();
        dispatch_block_t blk = dispatch_block_create(0, ^{});
        dispatch_block_perform(0, blk);
        os_activity_t act = os_activity_start("swift-probe", OS_ACTIVITY_FLAG_DEFAULT);
        os_activity_end(act);

        NSURLComponents *comp = [[NSURLComponents alloc] initWithString:@"https://example.org"];
        comp.queryItems = @[[NSURLQueryItem queryItemWithName:@"k" value:@"v"]];
        NSVisualEffectView *vev = [[NSVisualEffectView alloc] initWithFrame:NSMakeRect(0, 0, 10, 10)];
        LAContext *la = [[LAContext alloc] init];
        CFErrorRef err = NULL;
        SecAccessControlRef ac = SecAccessControlCreateWithFlags(
            kCFAllocatorDefault,
            kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
            kSecAccessControlUserPresence,
            &err);
        if (ac != NULL) CFRelease(ac);
        if (err != NULL) CFRelease(err);

        BOOL dyn = UTTypeIsDynamic(kUTTypeJSON);
        uint64_t cxx_ok = _ZGVZNKSt3__120__time_get_c_storageIcE3__XEvE1s +
                          _ZZNKSt3__120__time_get_c_storageIcE3__XEvE1s[0];
        printf("YosemiteSwiftRuntimeProbe: isCls=%d qos=%u vev=%d la=%d dyn=%d cxx=%llu\n",
               (int)isCls, (unsigned)qc, vev != nil, la != nil, (int)dyn,
               (unsigned long long)cxx_ok);
    }
    return 0;
}
