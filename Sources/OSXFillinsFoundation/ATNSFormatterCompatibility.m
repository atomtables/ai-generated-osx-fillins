#import "ATNSFormatterCompatibility.h"

#import <math.h>

static NSNumberFormatter *ATMakeDefaultUnitNumberFormatter(void)
{
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    [formatter setNumberStyle:NSNumberFormatterDecimalStyle];
    [formatter setMaximumFractionDigits:3];
    return formatter;
}

static BOOL ATLocaleUsesMetricSystem(NSNumberFormatter *formatter)
{
    NSLocale *locale = [formatter locale] ?: [NSLocale currentLocale];
    NSNumber *usesMetric = [locale objectForKey:NSLocaleUsesMetricSystem];
    return usesMetric == nil ? YES : [usesMetric boolValue];
}

static NSString *ATFormatUnitLabel(double value,
                                   NSFormattingUnitStyle style,
                                   NSString *shortUnit,
                                   NSString *mediumUnit,
                                   NSString *singularLong,
                                   NSString *pluralLong)
{
    switch (style) {
        case NSFormattingUnitStyleShort:
            return shortUnit;
        case NSFormattingUnitStyleLong:
            return (fabs(value - 1.0) < 1e-9) ? singularLong : pluralLong;
        case NSFormattingUnitStyleMedium:
        default:
            return mediumUnit;
    }
}

static NSString *ATCombineValueAndUnit(NSNumberFormatter *formatter,
                                       double value,
                                       NSFormattingUnitStyle style,
                                       NSString *unitString)
{
    NSString *numberString = [formatter stringFromNumber:@(value)] ?: [NSString stringWithFormat:@"%g", value];
    if (style == NSFormattingUnitStyleShort) {
        return [NSString stringWithFormat:@"%@%@", numberString, unitString];
    }
    return [NSString stringWithFormat:@"%@ %@", numberString, unitString];
}

@implementation NSLengthFormatter

@synthesize numberFormatter = _numberFormatter;

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _numberFormatter = ATMakeDefaultUnitNumberFormatter();
        _unitStyle = NSFormattingUnitStyleMedium;
        _forPersonHeightUse = NO;
    }
    return self;
}

- (NSNumberFormatter *)numberFormatter
{
    @synchronized(self) {
        if (_numberFormatter == nil) {
            _numberFormatter = ATMakeDefaultUnitNumberFormatter();
        }
        return _numberFormatter;
    }
}

- (void)setNumberFormatter:(NSNumberFormatter *)numberFormatter
{
    @synchronized(self) {
        _numberFormatter = [numberFormatter copy];
    }
}

- (NSString *)unitStringFromValue:(double)value unit:(NSLengthFormatterUnit)unit
{
    switch (unit) {
        case NSLengthFormatterUnitMillimeter:
            return ATFormatUnitLabel(value, _unitStyle, @"mm", @"mm", @"millimeter", @"millimeters");
        case NSLengthFormatterUnitCentimeter:
            return ATFormatUnitLabel(value, _unitStyle, @"cm", @"cm", @"centimeter", @"centimeters");
        case NSLengthFormatterUnitMeter:
            return ATFormatUnitLabel(value, _unitStyle, @"m", @"m", @"meter", @"meters");
        case NSLengthFormatterUnitKilometer:
            return ATFormatUnitLabel(value, _unitStyle, @"km", @"km", @"kilometer", @"kilometers");
        case NSLengthFormatterUnitInch:
            return ATFormatUnitLabel(value, _unitStyle, @"in", @"in", @"inch", @"inches");
        case NSLengthFormatterUnitFoot:
            return ATFormatUnitLabel(value, _unitStyle, @"ft", @"ft", @"foot", @"feet");
        case NSLengthFormatterUnitYard:
            return ATFormatUnitLabel(value, _unitStyle, @"yd", @"yd", @"yard", @"yards");
        case NSLengthFormatterUnitMile:
            return ATFormatUnitLabel(value, _unitStyle, @"mi", @"mi", @"mile", @"miles");
        default:
            return @"";
    }
}

- (NSString *)stringFromValue:(double)value unit:(NSLengthFormatterUnit)unit
{
    NSString *unitString = [self unitStringFromValue:value unit:unit];
    return ATCombineValueAndUnit([self numberFormatter], value, _unitStyle, unitString);
}

- (double)ATConvertedValueFromMeters:(double)meters unit:(NSLengthFormatterUnit *)outUnit
{
    BOOL metric = ATLocaleUsesMetricSystem([self numberFormatter]);
    double absMeters = fabs(meters);
    NSLengthFormatterUnit unit = NSLengthFormatterUnitMeter;
    double value = meters;

    if (metric) {
        if (_forPersonHeightUse) {
            unit = NSLengthFormatterUnitCentimeter;
            value = meters * 100.0;
        } else if (absMeters >= 1000.0) {
            unit = NSLengthFormatterUnitKilometer;
            value = meters / 1000.0;
        } else if (absMeters > 0.0 && absMeters < 0.01) {
            unit = NSLengthFormatterUnitMillimeter;
            value = meters * 1000.0;
        } else if (absMeters > 0.0 && absMeters < 1.0) {
            unit = NSLengthFormatterUnitCentimeter;
            value = meters * 100.0;
        } else {
            unit = NSLengthFormatterUnitMeter;
            value = meters;
        }
    } else {
        double feet = meters / 0.3048;
        if (_forPersonHeightUse) {
            unit = NSLengthFormatterUnitFoot;
            value = feet;
        } else if (fabs(meters) >= 1609.344) {
            unit = NSLengthFormatterUnitMile;
            value = meters / 1609.344;
        } else if (fabs(feet) >= 3.0) {
            unit = NSLengthFormatterUnitYard;
            value = meters / 0.9144;
        } else if (fabs(feet) >= 1.0) {
            unit = NSLengthFormatterUnitFoot;
            value = feet;
        } else {
            unit = NSLengthFormatterUnitInch;
            value = meters / 0.0254;
        }
    }

    if (outUnit != NULL) {
        *outUnit = unit;
    }
    return value;
}

- (NSString *)unitStringFromMeters:(double)numberInMeters usedUnit:(NSLengthFormatterUnit *)unitp
{
    NSLengthFormatterUnit unit = NSLengthFormatterUnitMeter;
    double value = [self ATConvertedValueFromMeters:numberInMeters unit:&unit];
    if (unitp != NULL) {
        *unitp = unit;
    }
    return [self unitStringFromValue:value unit:unit];
}

- (NSString *)stringFromMeters:(double)numberInMeters
{
    NSLengthFormatterUnit unit = NSLengthFormatterUnitMeter;
    double value = [self ATConvertedValueFromMeters:numberInMeters unit:&unit];
    return [self stringFromValue:value unit:unit];
}

- (NSString *)stringForObjectValue:(id)obj
{
    if (![obj isKindOfClass:[NSNumber class]]) {
        return nil;
    }
    return [self stringFromMeters:[(NSNumber *)obj doubleValue]];
}

- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error
{
    (void)obj;
    (void)string;
    if (error != NULL) {
        *error = @"NSLengthFormatter does not support parsing.";
    }
    return NO;
}

@end

@implementation NSMassFormatter

@synthesize numberFormatter = _numberFormatter;

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _numberFormatter = ATMakeDefaultUnitNumberFormatter();
        _unitStyle = NSFormattingUnitStyleMedium;
        _forPersonMassUse = NO;
    }
    return self;
}

- (NSNumberFormatter *)numberFormatter
{
    @synchronized(self) {
        if (_numberFormatter == nil) {
            _numberFormatter = ATMakeDefaultUnitNumberFormatter();
        }
        return _numberFormatter;
    }
}

- (void)setNumberFormatter:(NSNumberFormatter *)numberFormatter
{
    @synchronized(self) {
        _numberFormatter = [numberFormatter copy];
    }
}

- (NSString *)unitStringFromValue:(double)value unit:(NSMassFormatterUnit)unit
{
    switch (unit) {
        case NSMassFormatterUnitGram:
            return ATFormatUnitLabel(value, _unitStyle, @"g", @"g", @"gram", @"grams");
        case NSMassFormatterUnitKilogram:
            return ATFormatUnitLabel(value, _unitStyle, @"kg", @"kg", @"kilogram", @"kilograms");
        case NSMassFormatterUnitOunce:
            return ATFormatUnitLabel(value, _unitStyle, @"oz", @"oz", @"ounce", @"ounces");
        case NSMassFormatterUnitPound:
            return ATFormatUnitLabel(value, _unitStyle, @"lb", @"lb", @"pound", @"pounds");
        case NSMassFormatterUnitStone:
            return ATFormatUnitLabel(value, _unitStyle, @"st", @"st", @"stone", @"stone");
        default:
            return @"";
    }
}

- (NSString *)stringFromValue:(double)value unit:(NSMassFormatterUnit)unit
{
    NSString *unitString = [self unitStringFromValue:value unit:unit];
    return ATCombineValueAndUnit([self numberFormatter], value, _unitStyle, unitString);
}

- (double)ATConvertedValueFromKilograms:(double)kg unit:(NSMassFormatterUnit *)outUnit
{
    BOOL metric = ATLocaleUsesMetricSystem([self numberFormatter]);
    NSMassFormatterUnit unit = NSMassFormatterUnitKilogram;
    double value = kg;

    if (metric) {
        if (!_forPersonMassUse && fabs(kg) > 0.0 && fabs(kg) < 1.0) {
            unit = NSMassFormatterUnitGram;
            value = kg * 1000.0;
        } else {
            unit = NSMassFormatterUnitKilogram;
            value = kg;
        }
    } else {
        double pounds = kg * 2.2046226218;
        if (!_forPersonMassUse && fabs(pounds) > 0.0 && fabs(pounds) < 1.0) {
            unit = NSMassFormatterUnitOunce;
            value = pounds * 16.0;
        } else {
            unit = NSMassFormatterUnitPound;
            value = pounds;
        }
    }

    if (outUnit != NULL) {
        *outUnit = unit;
    }
    return value;
}

- (NSString *)unitStringFromKilograms:(double)numberInKilograms usedUnit:(NSMassFormatterUnit *)unitp
{
    NSMassFormatterUnit unit = NSMassFormatterUnitKilogram;
    double value = [self ATConvertedValueFromKilograms:numberInKilograms unit:&unit];
    if (unitp != NULL) {
        *unitp = unit;
    }
    return [self unitStringFromValue:value unit:unit];
}

- (NSString *)stringFromKilograms:(double)numberInKilograms
{
    NSMassFormatterUnit unit = NSMassFormatterUnitKilogram;
    double value = [self ATConvertedValueFromKilograms:numberInKilograms unit:&unit];
    return [self stringFromValue:value unit:unit];
}

- (NSString *)stringForObjectValue:(id)obj
{
    if (![obj isKindOfClass:[NSNumber class]]) {
        return nil;
    }
    return [self stringFromKilograms:[(NSNumber *)obj doubleValue]];
}

- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error
{
    (void)obj;
    (void)string;
    if (error != NULL) {
        *error = @"NSMassFormatter does not support parsing.";
    }
    return NO;
}

@end

@implementation NSEnergyFormatter

@synthesize numberFormatter = _numberFormatter;

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _numberFormatter = ATMakeDefaultUnitNumberFormatter();
        _unitStyle = NSFormattingUnitStyleMedium;
        _forFoodEnergyUse = NO;
    }
    return self;
}

- (NSNumberFormatter *)numberFormatter
{
    @synchronized(self) {
        if (_numberFormatter == nil) {
            _numberFormatter = ATMakeDefaultUnitNumberFormatter();
        }
        return _numberFormatter;
    }
}

- (void)setNumberFormatter:(NSNumberFormatter *)numberFormatter
{
    @synchronized(self) {
        _numberFormatter = [numberFormatter copy];
    }
}

- (NSString *)unitStringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit
{
    switch (unit) {
        case NSEnergyFormatterUnitJoule:
            return ATFormatUnitLabel(value, _unitStyle, @"J", @"J", @"joule", @"joules");
        case NSEnergyFormatterUnitKilojoule:
            return ATFormatUnitLabel(value, _unitStyle, @"kJ", @"kJ", @"kilojoule", @"kilojoules");
        case NSEnergyFormatterUnitCalorie:
            return ATFormatUnitLabel(value, _unitStyle, @"cal", @"cal", @"calorie", @"calories");
        case NSEnergyFormatterUnitKilocalorie:
            if (_forFoodEnergyUse) {
                return ATFormatUnitLabel(value, _unitStyle, @"Cal", @"Cal", @"Calorie", @"Calories");
            }
            return ATFormatUnitLabel(value, _unitStyle, @"kcal", @"kcal", @"kilocalorie", @"kilocalories");
        default:
            return @"";
    }
}

- (NSString *)stringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit
{
    NSString *unitString = [self unitStringFromValue:value unit:unit];
    return ATCombineValueAndUnit([self numberFormatter], value, _unitStyle, unitString);
}

- (double)ATConvertedValueFromJoules:(double)joules unit:(NSEnergyFormatterUnit *)outUnit
{
    BOOL metric = ATLocaleUsesMetricSystem([self numberFormatter]);
    NSEnergyFormatterUnit unit = NSEnergyFormatterUnitJoule;
    double value = joules;

    if (metric) {
        if (fabs(joules) >= 1000.0) {
            unit = NSEnergyFormatterUnitKilojoule;
            value = joules / 1000.0;
        } else {
            unit = NSEnergyFormatterUnitJoule;
            value = joules;
        }
    } else {
        double kcal = joules / 4184.0;
        if (_forFoodEnergyUse || fabs(kcal) >= 1.0) {
            unit = NSEnergyFormatterUnitKilocalorie;
            value = kcal;
        } else {
            unit = NSEnergyFormatterUnitCalorie;
            value = joules / 4.184;
        }
    }

    if (outUnit != NULL) {
        *outUnit = unit;
    }
    return value;
}

- (NSString *)unitStringFromJoules:(double)numberInJoules usedUnit:(NSEnergyFormatterUnit *)unitp
{
    NSEnergyFormatterUnit unit = NSEnergyFormatterUnitJoule;
    double value = [self ATConvertedValueFromJoules:numberInJoules unit:&unit];
    if (unitp != NULL) {
        *unitp = unit;
    }
    return [self unitStringFromValue:value unit:unit];
}

- (NSString *)stringFromJoules:(double)numberInJoules
{
    NSEnergyFormatterUnit unit = NSEnergyFormatterUnitJoule;
    double value = [self ATConvertedValueFromJoules:numberInJoules unit:&unit];
    return [self stringFromValue:value unit:unit];
}

- (NSString *)stringForObjectValue:(id)obj
{
    if (![obj isKindOfClass:[NSNumber class]]) {
        return nil;
    }
    return [self stringFromJoules:[(NSNumber *)obj doubleValue]];
}

- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error
{
    (void)obj;
    (void)string;
    if (error != NULL) {
        *error = @"NSEnergyFormatter does not support parsing.";
    }
    return NO;
}

@end
