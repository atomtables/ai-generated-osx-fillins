#include "ATSecurityCompatibility.h"

const CFStringRef kSecAttrAccessControl = CFSTR("accc");
const CFStringRef kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly = CFSTR("akpu");
const CFStringRef kSecUseNoAuthenticationUI = CFSTR("u_AuthUI");
const CFStringRef kSecUseOperationPrompt    = CFSTR("u_OpPrompt");
const CFStringRef kSecUseCredentialReference = CFSTR("u_CredRef");

/* Backed by a CFMutableDictionaryRef so CFRetain/CFRelease/CFGetTypeID work safely on 10.9.
 * Note: OS X 10.9 does not enforce Touch ID / Secure Enclave access-control flags. */
static const CFStringRef kATSecACProtectionKey = CFSTR("_ATProtection");
static const CFStringRef kATSecACFlagsKey      = CFSTR("_ATFlags");

CFTypeID SecAccessControlGetTypeID(void)
{
    return CFDictionaryGetTypeID();
}

SecAccessControlRef SecAccessControlCreateWithFlags(CFAllocatorRef allocator,
                                                    CFTypeRef protection,
                                                    SecAccessControlCreateFlags flags,
                                                    CFErrorRef *error)
{
    if (protection == NULL) {
        if (error != NULL) {
            *error = CFErrorCreate(allocator,
                                   kCFErrorDomainOSStatus,
                                   errSecParam,
                                   NULL);
        }
        return NULL;
    }

    CFMutableDictionaryRef dict = CFDictionaryCreateMutable(allocator,
                                                            2,
                                                            &kCFTypeDictionaryKeyCallBacks,
                                                            &kCFTypeDictionaryValueCallBacks);
    if (dict == NULL) {
        if (error != NULL) {
            *error = CFErrorCreate(allocator,
                                   kCFErrorDomainOSStatus,
                                   errSecAllocate,
                                   NULL);
        }
        return NULL;
    }

    CFDictionarySetValue(dict, kATSecACProtectionKey, protection);
    CFIndex flagVal = (CFIndex)flags;
    CFNumberRef flagNum = CFNumberCreate(allocator, kCFNumberCFIndexType, &flagVal);
    if (flagNum != NULL) {
        CFDictionarySetValue(dict, kATSecACFlagsKey, flagNum);
        CFRelease(flagNum);
    }
    return (SecAccessControlRef)dict;
}
