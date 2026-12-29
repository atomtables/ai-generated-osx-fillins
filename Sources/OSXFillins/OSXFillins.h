#ifndef OSX_FILLINS_UMBRELLA_H
#define OSX_FILLINS_UMBRELLA_H

#import "ATCompatibilityMacros.h"
#import "ATRuntimeSupport.h"

/* System / C / POSIX / Dispatch / QoS / ObjC runtime */
#import "ATQoSCompatibility.h"
#import "ATDispatchBlockCompatibility.h"
#import "ATPosixAtCompatibility.h"
#import "ATCommonCryptoAndXattrCompatibility.h"
#import "ATTraceActivityCompatibility.h"
#import "ATMachOSwapAndSimdCompatibility.h"
#import "ATObjCRuntimeCompatibility.h"

/* CoreFoundation / LaunchServices / CoreText / CoreGraphics / Security */
#import "ATCoreFoundationCompatibility.h"
#import "ATLaunchServicesCompatibility.h"
#import "ATCoreTextAndGraphicsCompatibility.h"
#import "ATSecurityCompatibility.h"

/* Foundation */
#import "ATNSFoundationConstants.h"
#import "ATNSProcessInfoCompatibility.h"
#import "ATNSFileManagerCompatibility.h"
#import "ATNSStringCompatibility.h"
#import "ATNSGeometryCompatibility.h"
#import "ATNSOperationCompatibility.h"
#import "ATNSQualityOfService.h"
#import "ATNSStreamCompatibility.h"
#import "ATNSURLCompatibility.h"
#import "ATNSFileVersionCompatibility.h"
#import "ATNSURLCacheCompatibility.h"
#import "ATNSURLSessionCompatibility.h"
#import "ATNSFormatterCompatibility.h"
#import "ATNSDateFormatterCompatibility.h"
#import "ATNSDateFormattersCompatibility.h"
#import "ATNSURLQueryItemCompatibility.h"
#import "ATNSFileCoordinatorCompatibility.h"
#import "ATNSBackgroundActivityScheduler.h"
#import "ATNSUserActivityAndExtension.h"

/* AppKit */
#import "ATNSAppKitCompatibility.h"
#import "ATNSAppKitControlCompatibility.h"
#import "ATNSVisualEffectView.h"
#import "ATNSGestureRecognizer.h"
#import "ATNSViewControllerCompatibility.h"
#import "ATNSContainerViewControllers.h"
#import "ATNSStoryboard.h"
#import "ATNSAppKitMoreCompatibility.h"
#import "ATNSStatusBarAndPathAndAccessibility.h"

/* Swift Support */
#import "ATSwiftCompilerRT.h"
#import "ATSwiftSupport.h"

#endif /* OSX_FILLINS_UMBRELLA_H */
