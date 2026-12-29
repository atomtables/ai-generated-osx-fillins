#import <XCTest/XCTest.h>

#import "ATCommonCryptoAndXattrCompatibility.h"
#import "ATCoreDataCompatibility.h"
#import "ATCoreFoundationCompatibility.h"
#import "ATCoreTextAndGraphicsCompatibility.h"
#import "ATLaunchServicesCompatibility.h"
#import "ATLocalAuthCompatibility.h"
#import "ATNSBackgroundActivityScheduler.h"
#import "ATNSDateFormattersCompatibility.h"
#import "ATNSFileCoordinatorCompatibility.h"
#import "ATNSURLQueryItemCompatibility.h"
#import "ATNSUserActivityAndExtension.h"
#import "ATNotificationCenterCompatibility.h"
#import "ATObjCRuntimeCompatibility.h"
#import "ATQoSCompatibility.h"
#import "ATSceneKitCompatibility.h"
#import "ATSecurityCompatibility.h"
#import "ATSpriteKitCompatibility.h"
#import "ATSwiftCompilerRT.h"
#import "ATSwiftSupport.h"

@interface ATExpandedCompatibilityTests : XCTestCase
@end

@implementation ATExpandedCompatibilityTests

- (void)testURLQueryItemsAndComponents
{
    NSURLComponents *components = [[NSURLComponents alloc] initWithString:@"https://example.com/path"];
    components.queryItems = @[
        [NSURLQueryItem queryItemWithName:@"a" value:@"hello world"],
        [NSURLQueryItem queryItemWithName:@"flag" value:nil],
    ];
    XCTAssertNotNil(components.string);
    XCTAssertEqual([components.queryItems count], (NSUInteger)2);
    NSURLQueryItem *first = components.queryItems[0];
    XCTAssertEqualObjects(first.name, @"a");
    XCTAssertEqualObjects(first.value, @"hello world");
}

- (void)testDateComponentsAndIntervalFormatters
{
    NSDateComponents *dc = [[NSDateComponents alloc] init];
    dc.hour = 1;
    dc.minute = 10;
    NSString *formatted = [NSDateComponentsFormatter localizedStringFromDateComponents:dc
                                                                            unitsStyle:NSDateComponentsFormatterUnitsStyleAbbreviated];
    XCTAssertNotNil(formatted);

    NSDateIntervalFormatter *interval = [[NSDateIntervalFormatter alloc] init];
    interval.dateStyle = NSDateIntervalFormatterShortStyle;
    NSDate *now = [NSDate date];
    XCTAssertNotNil([interval stringFromDate:now toDate:[now dateByAddingTimeInterval:3600]]);
}

- (void)testCoreFoundationLaunchServicesCoreTextSecurity
{
    XCTAssertTrue(UTTypeIsDynamic(CFSTR("dyn.abc")));
    XCTAssertFalse(UTTypeIsDynamic(kUTTypeJSON));
    XCTAssertEqualObjects((__bridge NSString *)kUTTypeJSON, @"public.json");

    CFStringRef texts[kCTRubyPositionCount] = { CFSTR("kana"), NULL, NULL, NULL };
    CTRubyAnnotationRef ruby = CTRubyAnnotationCreate(kCTRubyAlignmentCenter, kCTRubyOverhangAuto, 0.5, texts);
    XCTAssertTrue(ruby != NULL);
    XCTAssertEqual(CTRubyAnnotationGetAlignment(ruby), kCTRubyAlignmentCenter);
    XCTAssertEqualObjects((__bridge NSString *)CTRubyAnnotationGetTextForPosition(ruby, kCTRubyPositionBefore), @"kana");
    CFRelease(ruby);

    CFErrorRef err = NULL;
    SecAccessControlRef ac = SecAccessControlCreateWithFlags(kCFAllocatorDefault,
                                                             kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
                                                             kSecAccessControlUserPresence,
                                                             &err);
    XCTAssertTrue(ac != NULL);
    CFRelease(ac);
}

- (void)testCoreDataLocalAuthNotificationCenterSwiftSupport
{
    NSBatchUpdateRequest *req = [NSBatchUpdateRequest batchUpdateRequestWithEntityName:@"Note"];
    XCTAssertEqualObjects(req.entityName, @"Note");
    XCTAssertEqual(req.requestType, NSBatchUpdateRequestType);

    LAContext *la = [[LAContext alloc] init];
    NSError *laError = nil;
    XCTAssertFalse([la canEvaluatePolicy:LAPolicyDeviceOwnerAuthenticationWithBiometrics error:&laError]);
    XCTAssertEqual(laError.code, LAErrorTouchIDNotAvailable);

    XCTAssertNotNil([NCWidgetController defaultWidgetController]);
    XCTAssertTrue(object_isClass([NSObject class]));
    XCTAssertFalse(object_isClass(@"hello"));
    XCTAssertNotNil([ATSwiftSupport compatibilityVersion]);
    XCTAssertEqual(__isOSVersionAtLeast(10, 0, 0), 1);
}

- (void)testBackgroundSchedulerAndItemProvider
{
    NSBackgroundActivityScheduler *sched = [[NSBackgroundActivityScheduler alloc] initWithIdentifier:@"com.example.sync"];
    XCTAssertEqualObjects(sched.identifier, @"com.example.sync");
    [sched invalidate];

    NSItemProvider *provider = [[NSItemProvider alloc] initWithItem:@"payload"
                                                     typeIdentifier:(__bridge NSString *)kUTTypeUTF8PlainText];
    XCTAssertTrue([provider hasItemConformingToTypeIdentifier:(__bridge NSString *)kUTTypePlainText]);

    NSUserActivity *activity = [[NSUserActivity alloc] initWithActivityType:(__bridge NSString *)CFSTR("com.example.edit")];
    [activity addUserInfoEntriesFromDictionary:@{ @"key" : @"val" }];
    XCTAssertEqualObjects(activity.userInfo[@"key"], @"val");
}

- (void)testSceneKitAndSpriteKit
{
    XCTAssertTrue(SCNMatrix4IsIdentity(SCNMatrix4Identity));
    SCNNode *root = [SCNNode node];
    SCNNode *child = [SCNNode node];
    [root addChildNode:child];
    __block NSUInteger visited = 0;
    [root enumerateChildNodesUsingBlock:^(__unused SCNNode *node, __unused BOOL *stop) {
        visited++;
    }];
    XCTAssertEqual(visited, (NSUInteger)1);

    SKShapeNode *circle = [SKShapeNode shapeNodeWithCircleOfRadius:10.0];
    XCTAssertNotNil(circle);
}

@end
