#ifndef AT_LAUNCH_SERVICES_COMPATIBILITY_H
#define AT_LAUNCH_SERVICES_COMPATIBILITY_H

#include <ApplicationServices/ApplicationServices.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreServices/CoreServices.h>
#include <stdbool.h>

#if defined(__cplusplus)
extern "C" {
#endif

/* OS X 10.10 LaunchServices functions */
CFURLRef LSCopyDefaultApplicationURLForURL(CFURLRef inURL,
                                           LSRolesMask inRoleMask,
                                           CFErrorRef *outError);
CFURLRef LSCopyDefaultApplicationURLForContentType(CFStringRef inContentType,
                                                   LSRolesMask inRoleMask,
                                                   CFErrorRef *outError);
CFArrayRef LSCopyApplicationURLsForBundleIdentifier(CFStringRef inBundleIdentifier,
                                                    CFErrorRef *outError);
CFURLRef LSSharedFileListItemCopyResolvedURL(LSSharedFileListItemRef inItem,
                                             uint32_t inFlags,
                                             CFErrorRef *outError);

/* OS X 10.10 UTType functions */
CFArrayRef UTTypeCopyAllTagsWithClass(CFStringRef inUTI, CFStringRef inTagClass);
Boolean UTTypeIsDeclared(CFStringRef inUTI);
Boolean UTTypeIsDynamic(CFStringRef inUTI);

/* OS X 10.10 kUTType constants (verified verbatim from MacOSX10.10.sdk UTCoreTypes.h) */
extern const CFStringRef kUTTypeExecutable;
extern const CFStringRef kUTTypeURLBookmarkData;
extern const CFStringRef kUTTypeDelimitedText;
extern const CFStringRef kUTTypeCommaSeparatedText;
extern const CFStringRef kUTTypeTabSeparatedText;
extern const CFStringRef kUTTypeUTF8TabSeparatedText;
extern const CFStringRef kUTTypeAssemblyLanguageSource;
extern const CFStringRef kUTTypeScript;
extern const CFStringRef kUTTypeAppleScript;
extern const CFStringRef kUTTypeOSAScript;
extern const CFStringRef kUTTypeOSAScriptBundle;
extern const CFStringRef kUTTypeJavaScript;
extern const CFStringRef kUTTypeShellScript;
extern const CFStringRef kUTTypePerlScript;
extern const CFStringRef kUTTypePythonScript;
extern const CFStringRef kUTTypeRubyScript;
extern const CFStringRef kUTTypePHPScript;
extern const CFStringRef kUTTypeJSON;
extern const CFStringRef kUTTypePropertyList;
extern const CFStringRef kUTTypeXMLPropertyList;
extern const CFStringRef kUTTypeBinaryPropertyList;
extern const CFStringRef kUTTypeRawImage;
extern const CFStringRef kUTTypeScalableVectorGraphics;
extern const CFStringRef kUTTypeMPEG2Video;
extern const CFStringRef kUTTypeMPEG2TransportStream;
extern const CFStringRef kUTTypeAppleProtectedMPEG4Video;
extern const CFStringRef kUTTypeAVIMovie;
extern const CFStringRef kUTTypeAudioInterchangeFileFormat;
extern const CFStringRef kUTTypeWaveformAudio;
extern const CFStringRef kUTTypeMIDIAudio;
extern const CFStringRef kUTTypePlaylist;
extern const CFStringRef kUTTypeM3UPlaylist;
extern const CFStringRef kUTTypePluginBundle;
extern const CFStringRef kUTTypeSpotlightImporter;
extern const CFStringRef kUTTypeQuickLookGenerator;
extern const CFStringRef kUTTypeXPCService;
extern const CFStringRef kUTTypeUnixExecutable;
extern const CFStringRef kUTTypeWindowsExecutable;
extern const CFStringRef kUTTypeJavaClass;
extern const CFStringRef kUTTypeJavaArchive;
extern const CFStringRef kUTTypeSystemPreferencesPane;
extern const CFStringRef kUTTypeGNUZipArchive;
extern const CFStringRef kUTTypeBzip2Archive;
extern const CFStringRef kUTTypeZipArchive;
extern const CFStringRef kUTTypeSpreadsheet;
extern const CFStringRef kUTTypePresentation;
extern const CFStringRef kUTTypeToDoItem;
extern const CFStringRef kUTTypeCalendarEvent;
extern const CFStringRef kUTTypeEmailMessage;
extern const CFStringRef kUTTypeInternetLocation;
extern const CFStringRef kUTTypeFont;
extern const CFStringRef kUTTypeBookmark;
extern const CFStringRef kUTType3DContent;
extern const CFStringRef kUTTypePKCS12;
extern const CFStringRef kUTTypeX509Certificate;
extern const CFStringRef kUTTypeElectronicPublication;
extern const CFStringRef kUTTypeLog;

#if defined(__cplusplus)
}
#endif

#endif /* AT_LAUNCH_SERVICES_COMPATIBILITY_H */
