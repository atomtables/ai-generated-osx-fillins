#ifndef AT_COREFOUNDATION_COMPATIBILITY_H
#define AT_COREFOUNDATION_COMPATIBILITY_H

#include <CoreFoundation/CoreFoundation.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

/* OS X 10.10 CoreFoundation functions */
CFStringRef CFBundleCopyLocalizedStringForLocalization(CFBundleRef bundle,
                                                       CFStringRef key,
                                                       CFStringRef value,
                                                       CFStringRef tableName,
                                                       CFStringRef localizationName);

CFStringRef CFStringTokenizerCopyBestStringLanguageWithHints(CFStringRef string,
                                                             CFRange range,
                                                             CFArrayRef hints);

/* OS X 10.10 CoreFoundation calendar identifiers */
extern const CFStringRef kCFCalendarIdentifierIslamicTabular;
extern const CFStringRef kCFCalendarIdentifierIslamicUmmAlQura;
extern const CFStringRef kCFIslamicTabularCalendar;
extern const CFStringRef kCFIslamicUmmAlQuraCalendar;
extern const CFStringRef NSCalendarIdentifierIslamicTabular;
extern const CFStringRef NSCalendarIdentifierIslamicUmmAlQura;

/* OS X 10.10 CoreFoundation URL & thumbnail keys (CF and NS toll-free symbols) */
extern const CFStringRef kCFURLAddedToDirectoryDateKey;
extern const CFStringRef kCFURLBookmarkFileProviderStringKey;
extern const CFStringRef kCFURLDocumentIdentifierKey;
extern const CFStringRef kCFURLGenerationIdentifierKey;
extern const CFStringRef kCFURLQuarantinePropertiesKey;
extern const CFStringRef kCFURLThumbnailDictionaryKey;
extern const CFStringRef kCFURLThumbnailKey;
extern const CFStringRef kCFThumbnail1024x1024SizeKey;
extern const CFStringRef kCFURLUbiquitousItemContainerDisplayNameKey;
extern const CFStringRef kCFURLUbiquitousItemDownloadRequestedKey;
extern const CFStringRef kCFURLUbiquitousItemIsSharedKey;
extern const CFStringRef kCFURLUbiquitousSharedItemOwnerNameKey;
extern const CFStringRef kCFURLUbiquitousSharedItemPermissionsKey;
extern const CFStringRef kCFURLUbiquitousSharedItemReadOnlyPermissions;
extern const CFStringRef kCFURLUbiquitousSharedItemReadWritePermissions;
extern const CFStringRef kCFURLUbiquitousSharedItemRoleKey;
extern const CFStringRef kCFURLUbiquitousSharedItemRoleOwner;
extern const CFStringRef kCFURLUbiquitousSharedItemRoleParticipant;

extern const CFStringRef NSURLAddedToDirectoryDateKey;
extern const CFStringRef NSURLDocumentIdentifierKey;
extern const CFStringRef NSURLGenerationIdentifierKey;
extern const CFStringRef NSURLQuarantinePropertiesKey;
extern const CFStringRef NSURLThumbnailDictionaryKey;
extern const CFStringRef NSURLThumbnailKey;
extern const CFStringRef NSThumbnail1024x1024SizeKey;
extern const CFStringRef NSURLUbiquitousItemContainerDisplayNameKey;
extern const CFStringRef NSURLUbiquitousItemDownloadRequestedKey;
extern const CFStringRef NSURLUbiquitousItemIsSharedKey;
extern const CFStringRef NSURLUbiquitousSharedItemOwnerNameKey;
extern const CFStringRef NSURLUbiquitousSharedItemPermissionsKey;
extern const CFStringRef NSURLUbiquitousSharedItemReadOnlyPermissions;
extern const CFStringRef NSURLUbiquitousSharedItemReadWritePermissions;
extern const CFStringRef NSURLUbiquitousSharedItemRoleKey;
extern const CFStringRef NSURLUbiquitousSharedItemRoleOwner;
extern const CFStringRef NSURLUbiquitousSharedItemRoleParticipant;

/* OS X 10.10 CFNetwork SPI referenced by MediaToolbox */
void _CFURLRequestSetAllowedProtocolTypes(const void *request, uint64_t allowedProtocolTypes);

#if defined(__cplusplus)
}
#endif

#endif /* AT_COREFOUNDATION_COMPATIBILITY_H */
