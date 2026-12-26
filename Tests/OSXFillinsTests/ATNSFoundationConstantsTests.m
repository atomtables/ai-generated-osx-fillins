#import <XCTest/XCTest.h>

#import "ATNSFoundationConstants.h"

@interface ATNSFoundationConstantsTests : XCTestCase
@end

@implementation ATNSFoundationConstantsTests

- (void)testIslamicCalendarIdentifiers
{
    XCTAssertEqualObjects(@"islamic-tbla", NSCalendarIdentifierIslamicTabular);
    XCTAssertEqualObjects(@"islamic-umalqura", NSCalendarIdentifierIslamicUmmAlQura);
}

- (void)testURLSessionTaskPriorityConstants
{
    XCTAssertEqual(0.5f, NSURLSessionTaskPriorityDefault);
    XCTAssertEqual(0.25f, NSURLSessionTaskPriorityLow);
    XCTAssertEqual(0.75f, NSURLSessionTaskPriorityHigh);
}

- (void)testNewFoundationResourceKeys
{
    XCTAssertEqualObjects(@"NSStringEncodingDetectionSuggestedEncodingsKey",
                          NSStringEncodingDetectionSuggestedEncodingsKey);
    XCTAssertEqualObjects(@"NSURLGenerationIdentifierKey", NSURLGenerationIdentifierKey);
    XCTAssertEqualObjects(@"NSUserActivityTypeBrowsingWeb", NSUserActivityTypeBrowsingWeb);
}

@end
