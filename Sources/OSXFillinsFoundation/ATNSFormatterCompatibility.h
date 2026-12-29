#import <Foundation/Foundation.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSFormattingContext) {
    NSFormattingContextUnknown             = 0,
    NSFormattingContextDynamic             = 1,
    NSFormattingContextStandalone          = 2,
    NSFormattingContextListItem            = 3,
    NSFormattingContextBeginningOfSentence = 4,
    NSFormattingContextMiddleOfSentence    = 5,
};

typedef NS_ENUM(NSInteger, NSFormattingUnitStyle) {
    NSFormattingUnitStyleShort  = 1,
    NSFormattingUnitStyleMedium = 2,
    NSFormattingUnitStyleLong   = 3,
};

typedef NS_ENUM(NSInteger, NSLengthFormatterUnit) {
    NSLengthFormatterUnitMillimeter = 8,
    NSLengthFormatterUnitCentimeter = 9,
    NSLengthFormatterUnitMeter      = 11,
    NSLengthFormatterUnitKilometer  = 14,
    NSLengthFormatterUnitInch       = (5 << 8) + 1,
    NSLengthFormatterUnitFoot       = (5 << 8) + 2,
    NSLengthFormatterUnitYard       = (5 << 8) + 3,
    NSLengthFormatterUnitMile       = (5 << 8) + 4,
};

typedef NS_ENUM(NSInteger, NSMassFormatterUnit) {
    NSMassFormatterUnitGram     = 11,
    NSMassFormatterUnitKilogram = 14,
    NSMassFormatterUnitOunce    = (6 << 8) + 1,
    NSMassFormatterUnitPound    = (6 << 8) + 2,
    NSMassFormatterUnitStone    = (6 << 8) + 3,
};

typedef NS_ENUM(NSInteger, NSEnergyFormatterUnit) {
    NSEnergyFormatterUnitJoule       = 11,
    NSEnergyFormatterUnitKilojoule   = 14,
    NSEnergyFormatterUnitCalorie     = (7 << 8) + 1,
    NSEnergyFormatterUnitKilocalorie = (7 << 8) + 2,
};
#endif

@interface NSLengthFormatter : NSFormatter
@property (copy) NSNumberFormatter *numberFormatter;
@property NSFormattingUnitStyle unitStyle;
@property (getter=isForPersonHeightUse) BOOL forPersonHeightUse;
- (NSString *)stringFromValue:(double)value unit:(NSLengthFormatterUnit)unit;
- (NSString *)stringFromMeters:(double)numberInMeters;
- (NSString *)unitStringFromValue:(double)value unit:(NSLengthFormatterUnit)unit;
- (NSString *)unitStringFromMeters:(double)numberInMeters usedUnit:(NSLengthFormatterUnit *)unitp;
- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error;
@end

@interface NSMassFormatter : NSFormatter
@property (copy) NSNumberFormatter *numberFormatter;
@property NSFormattingUnitStyle unitStyle;
@property (getter=isForPersonMassUse) BOOL forPersonMassUse;
- (NSString *)stringFromValue:(double)value unit:(NSMassFormatterUnit)unit;
- (NSString *)stringFromKilograms:(double)numberInKilograms;
- (NSString *)unitStringFromValue:(double)value unit:(NSMassFormatterUnit)unit;
- (NSString *)unitStringFromKilograms:(double)numberInKilograms usedUnit:(NSMassFormatterUnit *)unitp;
- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error;
@end

@interface NSEnergyFormatter : NSFormatter
@property (copy) NSNumberFormatter *numberFormatter;
@property NSFormattingUnitStyle unitStyle;
@property (getter=isForFoodEnergyUse) BOOL forFoodEnergyUse;
- (NSString *)stringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit;
- (NSString *)stringFromJoules:(double)numberInJoules;
- (NSString *)unitStringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit;
- (NSString *)unitStringFromJoules:(double)numberInJoules usedUnit:(NSEnergyFormatterUnit *)unitp;
- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error;
@end
