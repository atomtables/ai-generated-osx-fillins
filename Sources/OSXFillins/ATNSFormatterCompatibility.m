#import "ATNSFormatterCompatibility.h"

static NSString *ATFormatterNumber(double value, NSFormattingUnitStyle style)
{
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    formatter.numberStyle = NSNumberFormatterDecimalStyle;
    formatter.maximumFractionDigits = style == NSFormattingUnitStyleLong ? 3 : 1;
    return [formatter stringFromNumber:@(value)];
}

@implementation NSLengthFormatter
- (instancetype)init
{
    if (self = [super init]) {
        _unitStyle = NSFormattingUnitStyleLong;
    }
    return self;
}
- (NSLengthFormatterUnit)forTargetSystem
{
    return NSLengthFormatterUnitMeter;
}
- (NSString *)stringFromValue:(double)value unit:(NSLengthFormatterUnit)unit
{
    NSString *unitName = nil;
    switch (unit) {
        case NSLengthFormatterUnitMillimeter: unitName = @"mm"; break;
        case NSLengthFormatterUnitCentimeter: unitName = @"cm"; break;
        case NSLengthFormatterUnitMeter: unitName = @"m"; break;
        case NSLengthFormatterUnitKilometer: unitName = @"km"; break;
        case NSLengthFormatterUnitInch: unitName = @"in"; break;
        case NSLengthFormatterUnitFoot: unitName = @"ft"; break;
        case NSLengthFormatterUnitYard: unitName = @"yd"; break;
        case NSLengthFormatterUnitMile: unitName = @"mi"; break;
    }
    return [NSString stringWithFormat:@"%@ %@", ATFormatterNumber(value, self.unitStyle), unitName];
}
- (NSString *)stringFromMeters:(double)value
{
    if (value >= 1000.0) {
        return [self stringFromValue:value / 1000.0 unit:NSLengthFormatterUnitKilometer];
    }
    return [self stringFromValue:value unit:NSLengthFormatterUnitMeter];
}
- (double)targetUnitFromMeters:(double)meters
{
    return meters;
}
- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error
{
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    NSNumber *number = [formatter numberFromString:string];
    if (number == nil) {
        if (error != NULL) *error = @"Unable to parse length";
        return NO;
    }
    if (obj != NULL) *obj = number;
    return YES;
}
@end

@implementation NSMassFormatter
- (instancetype)init
{
    if (self = [super init]) _unitStyle = NSFormattingUnitStyleLong;
    return self;
}
- (NSString *)stringFromValue:(double)value unit:(NSMassFormatterUnit)unit
{
    NSString *unitName = nil;
    switch (unit) {
        case NSMassFormatterUnitGram: unitName = @"g"; break;
        case NSMassFormatterUnitKilogram: unitName = @"kg"; break;
        case NSMassFormatterUnitOunce: unitName = @"oz"; break;
        case NSMassFormatterUnitPound: unitName = @"lb"; break;
        case NSMassFormatterUnitStone: unitName = @"st"; break;
    }
    return [NSString stringWithFormat:@"%@ %@", ATFormatterNumber(value, self.unitStyle), unitName];
}
- (NSString *)stringFromKilograms:(double)value
{
    return [self stringFromValue:value unit:NSMassFormatterUnitKilogram];
}
- (double)targetUnitFromKilograms:(double)kilograms
{
    return kilograms;
}
@end

@implementation NSEnergyFormatter
- (instancetype)init
{
    if (self = [super init]) _unitStyle = NSFormattingUnitStyleLong;
    return self;
}
- (NSString *)stringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit
{
    NSString *unitName = nil;
    switch (unit) {
        case NSEnergyFormatterUnitJoule: unitName = @"J"; break;
        case NSEnergyFormatterUnitKilojoule: unitName = @"kJ"; break;
        case NSEnergyFormatterUnitKilocalorie: unitName = @"kcal"; break;
        case NSEnergyFormatterUnitCalorie: unitName = @"cal"; break;
    }
    return [NSString stringWithFormat:@"%@ %@", ATFormatterNumber(value, self.unitStyle), unitName];
}
- (NSString *)stringFromJoules:(double)value
{
    if (value >= 1000.0) return [self stringFromValue:value / 1000.0 unit:NSEnergyFormatterUnitKilojoule];
    return [self stringFromValue:value unit:NSEnergyFormatterUnitJoule];
}
- (double)targetUnitFromJoules:(double)joules
{
    return joules;
}
@end
