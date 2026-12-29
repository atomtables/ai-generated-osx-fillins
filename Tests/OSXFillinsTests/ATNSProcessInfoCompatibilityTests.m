#import <XCTest/XCTest.h>
#import <Carbon/Carbon.h>

#import "ATNSProcessInfoCompatibility.h"

@interface ATNSProcessInfoCompatibilityTests : XCTestCase
@end

@implementation ATNSProcessInfoCompatibilityTests

- (void)testCurrentVersionIsAtLeastItself
{
    SInt32 majorVersion = 0;
    SInt32 minorVersion = 0;
    SInt32 patchVersion = 0;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    XCTAssertEqual(noErr, Gestalt(gestaltSystemVersionMajor, &majorVersion));
    XCTAssertEqual(noErr, Gestalt(gestaltSystemVersionMinor, &minorVersion));
    XCTAssertEqual(noErr, Gestalt(gestaltSystemVersionBugFix, &patchVersion));
#pragma clang diagnostic pop

    NSOperatingSystemVersion currentVersion = {
        majorVersion,
        minorVersion,
        patchVersion
    };
    NSProcessInfo *processInfo = [NSProcessInfo processInfo];
    NSOperatingSystemVersion reportedVersion = [processInfo operatingSystemVersion];

    XCTAssertEqual(reportedVersion.majorVersion, currentVersion.majorVersion);
    XCTAssertEqual(reportedVersion.minorVersion, currentVersion.minorVersion);
    XCTAssertEqual(reportedVersion.patchVersion, currentVersion.patchVersion);
    XCTAssertTrue([processInfo isOperatingSystemAtLeastVersion:currentVersion]);
}

- (void)testVersionComparisonUsesAllComponents
{
    SInt32 majorVersion = 0;
    SInt32 minorVersion = 0;
    SInt32 patchVersion = 0;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    XCTAssertEqual(noErr, Gestalt(gestaltSystemVersionMajor, &majorVersion));
    XCTAssertEqual(noErr, Gestalt(gestaltSystemVersionMinor, &minorVersion));
    XCTAssertEqual(noErr, Gestalt(gestaltSystemVersionBugFix, &patchVersion));
#pragma clang diagnostic pop

    NSOperatingSystemVersion futureMajorVersion = { majorVersion + 1, 0, 0 };
    NSOperatingSystemVersion futureMinorVersion = { majorVersion, minorVersion + 1, 0 };
    NSOperatingSystemVersion futurePatchVersion = { majorVersion, minorVersion, patchVersion + 1 };
    NSProcessInfo *processInfo = [NSProcessInfo processInfo];

    XCTAssertFalse([[NSProcessInfo processInfo] isOperatingSystemAtLeastVersion:futureMajorVersion]);
    XCTAssertFalse([processInfo isOperatingSystemAtLeastVersion:futureMinorVersion]);
    XCTAssertFalse([processInfo isOperatingSystemAtLeastVersion:futurePatchVersion]);
}

- (void)testUnsupportedThermalStateIsNominal
{
    XCTAssertEqual(NSProcessInfoThermalStateNominal, [[NSProcessInfo processInfo] thermalState]);
    XCTAssertNotNil(NSProcessInfoThermalStateDidChangeNotification);
}

@end
