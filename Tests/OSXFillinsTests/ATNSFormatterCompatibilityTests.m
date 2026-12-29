#import <XCTest/XCTest.h>

#import "ATNSFormatterCompatibility.h"

@interface ATNSFormatterCompatibilityTests : XCTestCase
@end

@implementation ATNSFormatterCompatibilityTests

- (void)testLengthFormatterEnumValuesAndDefaults
{
    XCTAssertEqual(NSLengthFormatterUnitInch, (5 << 8) + 1);
    XCTAssertEqual(NSLengthFormatterUnitFoot, (5 << 8) + 2);
    XCTAssertEqual(NSLengthFormatterUnitYard, (5 << 8) + 3);
    XCTAssertEqual(NSLengthFormatterUnitMile, (5 << 8) + 4);

    NSLengthFormatter *formatter = [[NSLengthFormatter alloc] init];
    XCTAssertEqual(formatter.unitStyle, NSFormattingUnitStyleMedium);
    XCTAssertNotNil(formatter.numberFormatter);
    XCTAssertNotNil([formatter stringFromValue:2.0 unit:NSLengthFormatterUnitMeter]);
    XCTAssertFalse([formatter getObjectValue:nil forString:@"2 m" errorDescription:nil]);
}

- (void)testMassFormatterEnumValuesAndFormatting
{
    XCTAssertEqual(NSMassFormatterUnitOunce, (6 << 8) + 1);
    XCTAssertEqual(NSMassFormatterUnitPound, (6 << 8) + 2);
    XCTAssertEqual(NSMassFormatterUnitStone, (6 << 8) + 3);

    NSMassFormatter *formatter = [[NSMassFormatter alloc] init];
    XCTAssertEqual(formatter.unitStyle, NSFormattingUnitStyleMedium);
    XCTAssertNotNil([formatter stringFromKilograms:5.0]);
    XCTAssertFalse([formatter getObjectValue:nil forString:@"5 kg" errorDescription:nil]);
}

- (void)testEnergyFormatterEnumValuesAndFormatting
{
    XCTAssertEqual(NSEnergyFormatterUnitCalorie, (7 << 8) + 1);
    XCTAssertEqual(NSEnergyFormatterUnitKilocalorie, (7 << 8) + 2);

    NSEnergyFormatter *formatter = [[NSEnergyFormatter alloc] init];
    formatter.forFoodEnergyUse = YES;
    XCTAssertEqual(formatter.unitStyle, NSFormattingUnitStyleMedium);
    NSString *unit = [formatter unitStringFromValue:100.0 unit:NSEnergyFormatterUnitKilocalorie];
    XCTAssertEqualObjects(unit, @"Cal");
    XCTAssertFalse([formatter getObjectValue:nil forString:@"100 Cal" errorDescription:nil]);
}

@end
