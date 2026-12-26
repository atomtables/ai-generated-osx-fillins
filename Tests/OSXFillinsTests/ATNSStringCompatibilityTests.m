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

@end
