#import <XCTest/XCTest.h>

#import "ATNSFormatterCompatibility.h"

@interface ATNSFormatterCompatibilityTests : XCTestCase
@end

@implementation ATNSFormatterCompatibilityTests
- (void)testLengthFormatter
{
    NSLengthFormatter *formatter = [[NSLengthFormatter alloc] init];
    XCTAssertTrue([[formatter stringFromMeters:1500.0] containsString:@"km"]);
}
- (void)testMassAndEnergyFormatter
{
    NSMassFormatter *mass = [[NSMassFormatter alloc] init];
    NSEnergyFormatter *energy = [[NSEnergyFormatter alloc] init];
    XCTAssertTrue([[mass stringFromKilograms:2.0] containsString:@"kg"]);
    XCTAssertTrue([[energy stringFromJoules:1500.0] containsString:@"kJ"]);
}
@end
