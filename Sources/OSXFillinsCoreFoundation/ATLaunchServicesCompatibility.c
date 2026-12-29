#include "ATLaunchServicesCompatibility.h"

const CFStringRef kUTTypeExecutable               = CFSTR("public.executable");
const CFStringRef kUTTypeURLBookmarkData          = CFSTR("com.apple.bookmark");
const CFStringRef kUTTypeDelimitedText            = CFSTR("public.delimited-values-text");
const CFStringRef kUTTypeCommaSeparatedText       = CFSTR("public.comma-separated-values-text");
const CFStringRef kUTTypeTabSeparatedText         = CFSTR("public.tab-separated-values-text");
const CFStringRef kUTTypeUTF8TabSeparatedText     = CFSTR("public.utf8-tab-separated-values-text");
const CFStringRef kUTTypeAssemblyLanguageSource   = CFSTR("public.assembly-source");
const CFStringRef kUTTypeScript                   = CFSTR("public.script");
const CFStringRef kUTTypeAppleScript              = CFSTR("com.apple.applescript.text");
const CFStringRef kUTTypeOSAScript                = CFSTR("com.apple.applescript.script");
const CFStringRef kUTTypeOSAScriptBundle          = CFSTR("com.apple.applescript.script-bundle");
const CFStringRef kUTTypeJavaScript               = CFSTR("com.netscape.javascript-source");
const CFStringRef kUTTypeShellScript              = CFSTR("public.shell-script");
const CFStringRef kUTTypePerlScript               = CFSTR("public.perl-script");
const CFStringRef kUTTypePythonScript             = CFSTR("public.python-script");
const CFStringRef kUTTypeRubyScript               = CFSTR("public.ruby-script");
const CFStringRef kUTTypePHPScript                = CFSTR("public.php-script");
const CFStringRef kUTTypeJSON                     = CFSTR("public.json");
const CFStringRef kUTTypePropertyList             = CFSTR("com.apple.property-list");
const CFStringRef kUTTypeXMLPropertyList          = CFSTR("com.apple.xml-property-list");
const CFStringRef kUTTypeBinaryPropertyList       = CFSTR("com.apple.binary-property-list");
const CFStringRef kUTTypeRawImage                 = CFSTR("public.camera-raw-image");
const CFStringRef kUTTypeScalableVectorGraphics   = CFSTR("public.svg-image");
const CFStringRef kUTTypeMPEG2Video               = CFSTR("public.mpeg-2-video");
const CFStringRef kUTTypeMPEG2TransportStream     = CFSTR("public.mpeg-2-transport-stream");
const CFStringRef kUTTypeAppleProtectedMPEG4Video = CFSTR("com.apple.protected-mpeg-4-video");
const CFStringRef kUTTypeAVIMovie                 = CFSTR("public.avi");
const CFStringRef kUTTypeAudioInterchangeFileFormat = CFSTR("public.aiff-audio");
const CFStringRef kUTTypeWaveformAudio            = CFSTR("com.microsoft.waveform-audio");
const CFStringRef kUTTypeMIDIAudio                = CFSTR("public.midi-audio");
const CFStringRef kUTTypePlaylist                 = CFSTR("public.playlist");
const CFStringRef kUTTypeM3UPlaylist              = CFSTR("public.m3u-playlist");
const CFStringRef kUTTypePluginBundle             = CFSTR("com.apple.plugin");
const CFStringRef kUTTypeSpotlightImporter        = CFSTR("com.apple.metadata-importer");
const CFStringRef kUTTypeQuickLookGenerator       = CFSTR("com.apple.quicklook-generator");
const CFStringRef kUTTypeXPCService               = CFSTR("com.apple.xpc-service");
const CFStringRef kUTTypeUnixExecutable           = CFSTR("public.unix-executable");
const CFStringRef kUTTypeWindowsExecutable        = CFSTR("com.microsoft.windows-executable");
const CFStringRef kUTTypeJavaClass                = CFSTR("com.sun.java-class");
const CFStringRef kUTTypeJavaArchive              = CFSTR("com.sun.java-archive");
const CFStringRef kUTTypeSystemPreferencesPane    = CFSTR("com.apple.systempreference.prefpane");
const CFStringRef kUTTypeGNUZipArchive            = CFSTR("org.gnu.gnu-zip-archive");
const CFStringRef kUTTypeBzip2Archive             = CFSTR("public.bzip2-archive");
const CFStringRef kUTTypeZipArchive               = CFSTR("public.zip-archive");
const CFStringRef kUTTypeSpreadsheet              = CFSTR("public.spreadsheet");
const CFStringRef kUTTypePresentation             = CFSTR("public.presentation");
const CFStringRef kUTTypeToDoItem                 = CFSTR("public.to-do-item");
const CFStringRef kUTTypeCalendarEvent            = CFSTR("public.calendar-event");
const CFStringRef kUTTypeEmailMessage             = CFSTR("public.email-message");
const CFStringRef kUTTypeInternetLocation         = CFSTR("com.apple.internet-location");
const CFStringRef kUTTypeFont                     = CFSTR("public.font");
const CFStringRef kUTTypeBookmark                 = CFSTR("public.bookmark");
const CFStringRef kUTType3DContent                = CFSTR("public.3d-content");
const CFStringRef kUTTypePKCS12                   = CFSTR("com.rsa.pkcs-12");
const CFStringRef kUTTypeX509Certificate          = CFSTR("public.x509-certificate");
const CFStringRef kUTTypeElectronicPublication    = CFSTR("org.idpf.epub-container");
const CFStringRef kUTTypeLog                      = CFSTR("public.log");

static void ATSetOSStatusError(CFErrorRef *outError, OSStatus status)
{
    if (outError != NULL) {
        *outError = CFErrorCreate(kCFAllocatorDefault,
                                  kCFErrorDomainOSStatus,
                                  status,
                                  NULL);
    }
}

CFURLRef LSCopyDefaultApplicationURLForURL(CFURLRef inURL,
                                           LSRolesMask inRoleMask,
                                           CFErrorRef *outError)
{
    if (inURL == NULL) {
        ATSetOSStatusError(outError, paramErr);
        return NULL;
    }
    CFURLRef appURL = NULL;
    OSStatus status = LSGetApplicationForURL(inURL, inRoleMask, NULL, &appURL);
    if (status != noErr || appURL == NULL) {
        ATSetOSStatusError(outError, status != noErr ? status : kLSApplicationNotFoundErr);
        return NULL;
    }
    return appURL;
}

CFURLRef LSCopyDefaultApplicationURLForContentType(CFStringRef inContentType,
                                                   LSRolesMask inRoleMask,
                                                   CFErrorRef *outError)
{
    if (inContentType == NULL) {
        ATSetOSStatusError(outError, paramErr);
        return NULL;
    }
    CFStringRef ext = UTTypeCopyPreferredTagWithClass(inContentType, kUTTagClassFilenameExtension);
    CFStringRef mime = UTTypeCopyPreferredTagWithClass(inContentType, kUTTagClassMIMEType);
    CFURLRef appURL = NULL;
    OSStatus status = LSGetApplicationForInfo(kLSUnknownType,
                                              kLSUnknownCreator,
                                              ext,
                                              inRoleMask,
                                              NULL,
                                              &appURL);
    if ((status != noErr || appURL == NULL) && mime != NULL) {
        CFStringRef handlerID = LSCopyDefaultRoleHandlerForContentType(inContentType, inRoleMask);
        if (handlerID != NULL) {
            status = LSFindApplicationForInfo(kLSUnknownCreator, handlerID, NULL, NULL, &appURL);
            CFRelease(handlerID);
        }
    }
    if (ext != NULL) {
        CFRelease(ext);
    }
    if (mime != NULL) {
        CFRelease(mime);
    }
    if (status != noErr || appURL == NULL) {
        ATSetOSStatusError(outError, status != noErr ? status : kLSApplicationNotFoundErr);
        return NULL;
    }
    return appURL;
}

CFArrayRef LSCopyApplicationURLsForBundleIdentifier(CFStringRef inBundleIdentifier,
                                                    CFErrorRef *outError)
{
    if (inBundleIdentifier == NULL) {
        ATSetOSStatusError(outError, paramErr);
        return NULL;
    }
    CFURLRef appURL = NULL;
    OSStatus status = LSFindApplicationForInfo(kLSUnknownCreator,
                                               inBundleIdentifier,
                                               NULL,
                                               NULL,
                                               &appURL);
    if (status != noErr || appURL == NULL) {
        ATSetOSStatusError(outError, status != noErr ? status : kLSApplicationNotFoundErr);
        return NULL;
    }
    const void *values[1] = { appURL };
    CFArrayRef result = CFArrayCreate(kCFAllocatorDefault,
                                      values,
                                      1,
                                      &kCFTypeArrayCallBacks);
    CFRelease(appURL);
    return result;
}

CFURLRef LSSharedFileListItemCopyResolvedURL(LSSharedFileListItemRef inItem,
                                             uint32_t inFlags,
                                             CFErrorRef *outError)
{
    if (inItem == NULL) {
        ATSetOSStatusError(outError, paramErr);
        return NULL;
    }
    CFURLRef url = NULL;
    OSStatus status = LSSharedFileListItemResolve(inItem, inFlags, &url, NULL);
    if (status != noErr || url == NULL) {
        ATSetOSStatusError(outError, status != noErr ? status : fnfErr);
        return NULL;
    }
    return url;
}

CFArrayRef UTTypeCopyAllTagsWithClass(CFStringRef inUTI, CFStringRef inTagClass)
{
    if (inUTI == NULL || inTagClass == NULL) {
        return CFArrayCreate(kCFAllocatorDefault, NULL, 0, &kCFTypeArrayCallBacks);
    }
    CFDictionaryRef decl = UTTypeCopyDeclaration(inUTI);
    if (decl == NULL) {
        return CFArrayCreate(kCFAllocatorDefault, NULL, 0, &kCFTypeArrayCallBacks);
    }
    CFArrayRef result = NULL;
    CFDictionaryRef tagSpec = (CFDictionaryRef)CFDictionaryGetValue(decl, kUTTypeTagSpecificationKey);
    if (tagSpec != NULL && CFGetTypeID(tagSpec) == CFDictionaryGetTypeID()) {
        CFTypeRef tags = CFDictionaryGetValue(tagSpec, inTagClass);
        if (tags != NULL) {
            if (CFGetTypeID(tags) == CFArrayGetTypeID()) {
                result = (CFArrayRef)CFRetain(tags);
            } else if (CFGetTypeID(tags) == CFStringGetTypeID()) {
                const void *values[1] = { tags };
                result = CFArrayCreate(kCFAllocatorDefault, values, 1, &kCFTypeArrayCallBacks);
            }
        }
    }
    CFRelease(decl);
    if (result == NULL) {
        result = CFArrayCreate(kCFAllocatorDefault, NULL, 0, &kCFTypeArrayCallBacks);
    }
    return result;
}

Boolean UTTypeIsDeclared(CFStringRef inUTI)
{
    if (inUTI == NULL) {
        return false;
    }
    CFDictionaryRef decl = UTTypeCopyDeclaration(inUTI);
    if (decl != NULL) {
        CFRelease(decl);
        return true;
    }
    return false;
}

Boolean UTTypeIsDynamic(CFStringRef inUTI)
{
    if (inUTI == NULL) {
        return false;
    }
    return CFStringHasPrefix(inUTI, CFSTR("dyn."));
}
