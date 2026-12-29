#ifndef AT_COREFOUNDATION_COMPATIBILITY_H
#define AT_COREFOUNDATION_COMPATIBILITY_H

#include <CoreFoundation/CoreFoundation.h>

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

/* OS X 10.10 CoreFoundation URL & thumbnail keys */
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

#if defined(__cplusplus)
}
#endif

#endif /* AT_COREFOUNDATION_COMPATIBILITY_H */
