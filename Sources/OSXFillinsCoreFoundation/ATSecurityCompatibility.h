#ifndef AT_SECURITY_COMPATIBILITY_H
#define AT_SECURITY_COMPATIBILITY_H

#include <CoreFoundation/CoreFoundation.h>
#include <Security/Security.h>

#if defined(__cplusplus)
extern "C" {
#endif

typedef struct __SecAccessControl *SecAccessControlRef;

typedef CF_OPTIONS(CFIndex, SecAccessControlCreateFlags) {
    kSecAccessControlUserPresence = 1 << 0,
};

CFTypeID SecAccessControlGetTypeID(void);
SecAccessControlRef SecAccessControlCreateWithFlags(CFAllocatorRef allocator,
                                                    CFTypeRef protection,
                                                    SecAccessControlCreateFlags flags,
                                                    CFErrorRef *error);

extern const CFStringRef kSecAttrAccessControl;
extern const CFStringRef kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly;
extern const CFStringRef kSecUseNoAuthenticationUI;
extern const CFStringRef kSecUseOperationPrompt;
extern const CFStringRef kSecUseCredentialReference;

enum {
    errSecCSWeakResourceEnvelope = -67007,
    errSecCSCancelled            = -67002,
};

#if defined(__cplusplus)
}
#endif

#endif /* AT_SECURITY_COMPATIBILITY_H */
