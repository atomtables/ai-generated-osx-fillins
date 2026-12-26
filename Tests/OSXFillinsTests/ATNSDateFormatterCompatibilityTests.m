#import <XCTest/XCTest.h>

#import "ATNSDateFormatterCompatibility.h"

@interface ATNSDateFormatterCompatibilityTests : XCTestCase
@end

@implementation ATNSDateFormatterCompatibilityTests

- (void)testLocalizedTemplateUsesFormatterLocale
{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US"];
    formatter.locale = locale;

    [formatter setLocalizedDateFormatFromTemplate:@"yyyyMMMMd"];

    NSString *expectedFormat = [NSDateFormatter dateFormatFromTemplate:@"yyyyMMMMd"
                                                               options:0
                                                                locale:locale];
    XCTAssertEqualObjects(expectedFormat, formatter.dateFormat);
}

@end
