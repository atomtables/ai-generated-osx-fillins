#import <XCTest/XCTest.h>

#import "ATNSStringCompatibility.h"

@interface ATNSStringCompatibilityTests : XCTestCase
@end

@implementation ATNSStringCompatibilityTests

- (void)testContainsStringUsesCaseSensitiveSearch
{
    NSString *string = @"Mavericks";

    XCTAssertTrue([string containsString:@"ver"]);
    XCTAssertFalse([string containsString:@"VER"]);
}

- (void)testLocalizedCaseInsensitiveContainsStringUsesCurrentLocale
{
    XCTAssertTrue([@"Mavericks" localizedCaseInsensitiveContainsString:@"MAVERICKS"]);
    XCTAssertFalse([@"Mavericks" localizedCaseInsensitiveContainsString:@"Yosemite"]);
}

- (void)testStringEncodingForDataConvertsUTF8
{
    NSData *data = [@"Mavericks" dataUsingEncoding:NSUTF8StringEncoding];
    NSString *converted = nil;
    BOOL lossy = YES;
    NSStringEncoding encoding = [NSString stringEncodingForData:data
                                                encodingOptions:nil
                                                convertedString:&converted
                                            usedLossyConversion:&lossy];

    XCTAssertEqual((NSStringEncoding)NSUTF8StringEncoding, encoding);
    XCTAssertEqualObjects(@"Mavericks", converted);
    XCTAssertFalse(lossy);
}

@end
