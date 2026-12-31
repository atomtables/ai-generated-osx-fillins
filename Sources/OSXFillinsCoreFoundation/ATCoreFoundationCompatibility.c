#include "ATCoreFoundationCompatibility.h"

const CFStringRef kCFCalendarIdentifierIslamicTabular   = CFSTR("islamic-tbla");
const CFStringRef kCFCalendarIdentifierIslamicUmmAlQura = CFSTR("islamic-umalqura");
const CFStringRef kCFIslamicTabularCalendar             = CFSTR("islamic-tbla");
const CFStringRef kCFIslamicUmmAlQuraCalendar           = CFSTR("islamic-umalqura");
const CFStringRef NSCalendarIdentifierIslamicTabular    = CFSTR("islamic-tbla");
const CFStringRef NSCalendarIdentifierIslamicUmmAlQura  = CFSTR("islamic-umalqura");

const CFStringRef kCFURLAddedToDirectoryDateKey               = CFSTR("NSURLAddedToDirectoryDateKey");
const CFStringRef kCFURLBookmarkFileProviderStringKey         = CFSTR("NSURLBookmarkFileProviderStringKey");
const CFStringRef kCFURLDocumentIdentifierKey                 = CFSTR("NSURLDocumentIdentifierKey");
const CFStringRef kCFURLGenerationIdentifierKey               = CFSTR("NSURLGenerationIdentifierKey");
const CFStringRef kCFURLQuarantinePropertiesKey               = CFSTR("NSURLQuarantinePropertiesKey");
const CFStringRef kCFURLThumbnailDictionaryKey                = CFSTR("NSURLThumbnailDictionaryKey");
const CFStringRef kCFURLThumbnailKey                          = CFSTR("NSURLThumbnailKey");
const CFStringRef kCFThumbnail1024x1024SizeKey                = CFSTR("NSThumbnail1024x1024SizeKey");
const CFStringRef kCFURLUbiquitousItemContainerDisplayNameKey = CFSTR("NSURLUbiquitousItemContainerDisplayNameKey");
const CFStringRef kCFURLUbiquitousItemDownloadRequestedKey    = CFSTR("NSURLUbiquitousItemDownloadRequestedKey");
const CFStringRef kCFURLUbiquitousItemIsSharedKey             = CFSTR("NSURLUbiquitousItemIsSharedKey");
const CFStringRef kCFURLUbiquitousSharedItemOwnerNameKey      = CFSTR("NSURLUbiquitousSharedItemOwnerNameKey");
const CFStringRef kCFURLUbiquitousSharedItemPermissionsKey    = CFSTR("NSURLUbiquitousSharedItemPermissionsKey");
const CFStringRef kCFURLUbiquitousSharedItemReadOnlyPermissions  = CFSTR("NSURLUbiquitousSharedItemReadOnlyPermissions");
const CFStringRef kCFURLUbiquitousSharedItemReadWritePermissions = CFSTR("NSURLUbiquitousSharedItemReadWritePermissions");
const CFStringRef kCFURLUbiquitousSharedItemRoleKey              = CFSTR("NSURLUbiquitousSharedItemRoleKey");
const CFStringRef kCFURLUbiquitousSharedItemRoleOwner            = CFSTR("NSURLUbiquitousSharedItemRoleOwner");
const CFStringRef kCFURLUbiquitousSharedItemRoleParticipant      = CFSTR("NSURLUbiquitousSharedItemRoleParticipant");

/* Toll-free bridged NSURL/NSThumbnail keys exported by CoreFoundation on OS X 10.10+ */
const CFStringRef NSURLAddedToDirectoryDateKey               = CFSTR("NSURLAddedToDirectoryDateKey");
const CFStringRef NSURLDocumentIdentifierKey                 = CFSTR("NSURLDocumentIdentifierKey");
const CFStringRef NSURLGenerationIdentifierKey               = CFSTR("NSURLGenerationIdentifierKey");
const CFStringRef NSURLQuarantinePropertiesKey               = CFSTR("NSURLQuarantinePropertiesKey");
const CFStringRef NSURLThumbnailDictionaryKey                = CFSTR("NSURLThumbnailDictionaryKey");
const CFStringRef NSURLThumbnailKey                          = CFSTR("NSURLThumbnailKey");
const CFStringRef NSThumbnail1024x1024SizeKey                = CFSTR("NSThumbnail1024x1024SizeKey");
const CFStringRef NSURLUbiquitousItemContainerDisplayNameKey = CFSTR("NSURLUbiquitousItemContainerDisplayNameKey");
const CFStringRef NSURLUbiquitousItemDownloadRequestedKey    = CFSTR("NSURLUbiquitousItemDownloadRequestedKey");
const CFStringRef NSURLUbiquitousItemIsSharedKey             = CFSTR("NSURLUbiquitousItemIsSharedKey");
const CFStringRef NSURLUbiquitousSharedItemOwnerNameKey      = CFSTR("NSURLUbiquitousSharedItemOwnerNameKey");
const CFStringRef NSURLUbiquitousSharedItemPermissionsKey    = CFSTR("NSURLUbiquitousSharedItemPermissionsKey");
const CFStringRef NSURLUbiquitousSharedItemReadOnlyPermissions  = CFSTR("NSURLUbiquitousSharedItemReadOnlyPermissions");
const CFStringRef NSURLUbiquitousSharedItemReadWritePermissions = CFSTR("NSURLUbiquitousSharedItemReadWritePermissions");
const CFStringRef NSURLUbiquitousSharedItemRoleKey              = CFSTR("NSURLUbiquitousSharedItemRoleKey");
const CFStringRef NSURLUbiquitousSharedItemRoleOwner            = CFSTR("NSURLUbiquitousSharedItemRoleOwner");
const CFStringRef NSURLUbiquitousSharedItemRoleParticipant      = CFSTR("NSURLUbiquitousSharedItemRoleParticipant");

CFStringRef CFBundleCopyLocalizedStringForLocalization(CFBundleRef bundle,
                                                       CFStringRef key,
                                                       CFStringRef value,
                                                       CFStringRef tableName,
                                                       CFStringRef localizationName)
{
    if (key == NULL) {
        return value != NULL ? (CFStringRef)CFRetain(value) : (CFStringRef)CFRetain(CFSTR(""));
    }
    if (bundle == NULL) {
        return (CFStringRef)CFRetain((value != NULL && CFStringGetLength(value) > 0) ? value : key);
    }

    CFStringRef effectiveTable = (tableName != NULL && CFStringGetLength(tableName) > 0)
                                 ? tableName
                                 : CFSTR("Localizable");
    CFURLRef stringsURL = NULL;
    if (localizationName != NULL && CFStringGetLength(localizationName) > 0) {
        stringsURL = CFBundleCopyResourceURLForLocalization(bundle,
                                                            effectiveTable,
                                                            CFSTR("strings"),
                                                            NULL,
                                                            localizationName);
    }
    if (stringsURL == NULL) {
        stringsURL = CFBundleCopyResourceURL(bundle, effectiveTable, CFSTR("strings"), NULL);
    }

    if (stringsURL != NULL) {
        CFReadStreamRef stream = CFReadStreamCreateWithFile(kCFAllocatorDefault, stringsURL);
        CFRelease(stringsURL);
        if (stream != NULL) {
            if (CFReadStreamOpen(stream)) {
                CFPropertyListRef plist = CFPropertyListCreateWithStream(kCFAllocatorDefault,
                                                                         stream,
                                                                         0,
                                                                         kCFPropertyListImmutable,
                                                                         NULL,
                                                                         NULL);
                CFReadStreamClose(stream);
                if (plist != NULL) {
                    if (CFGetTypeID(plist) == CFDictionaryGetTypeID()) {
                        CFTypeRef found = CFDictionaryGetValue((CFDictionaryRef)plist, key);
                        if (found != NULL && CFGetTypeID(found) == CFStringGetTypeID()) {
                            CFStringRef result = (CFStringRef)CFRetain(found);
                            CFRelease(plist);
                            CFRelease(stream);
                            return result;
                        }
                    }
                    CFRelease(plist);
                }
            }
            CFRelease(stream);
        }
    }

    if (value != NULL && CFStringGetLength(value) > 0) {
        return (CFStringRef)CFRetain(value);
    }
    return (CFStringRef)CFRetain(key);
}

CFStringRef CFStringTokenizerCopyBestStringLanguageWithHints(CFStringRef string,
                                                             CFRange range,
                                                             CFArrayRef hints)
{
    (void)hints;
    if (string == NULL) {
        return NULL;
    }
    return CFStringTokenizerCopyBestStringLanguage(string, range);
}

void _CFURLRequestSetAllowedProtocolTypes(const void *request, uint64_t allowedProtocolTypes)
{
    (void)request;
    (void)allowedProtocolTypes;
}
