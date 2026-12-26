#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, NSFormattingContext) {
    NSFormattingContextUnknown = 0,
    NSFormattingContextDynamic = 1,
    NSFormattingContextStandalone = 2,
    NSFormattingContextListItem = 3,
    NSFormattingContextBeginningOfSentence = 4,
    NSFormattingContextMiddleOfSentence = 5,
    NSFormattingContextEndOfSentence = 6
};

typedef NS_ENUM(NSInteger, NSFormattingUnitStyle) {
    NSFormattingUnitStyleDefault = 0,
    NSFormattingUnitStyleShort = 1,
    NSFormattingUnitStyleMedium = 2,
    NSFormattingUnitStyleLong = 3
};

typedef NS_ENUM(NSInteger, NSLengthFormatterUnit) {
    NSLengthFormatterUnitMillimeter = 8,
    NSLengthFormatterUnitCentimeter = 9,
    NSLengthFormatterUnitMeter = 11,
    NSLengthFormatterUnitKilometer = 14,
    NSLengthFormatterUnitInch = 5,
    NSLengthFormatterUnitFoot = 6,
    NSLengthFormatterUnitYard = 7,
    NSLengthFormatterUnitMile = 10
};

typedef NS_ENUM(NSInteger, NSMassFormatterUnit) {
    NSMassFormatterUnitGram = 11,
    NSMassFormatterUnitKilogram = 14,
    NSMassFormatterUnitOunce = 6,
    NSMassFormatterUnitPound = 7,
    NSMassFormatterUnitStone = 8
};

typedef NS_ENUM(NSInteger, NSEnergyFormatterUnit) {
    NSEnergyFormatterUnitJoule = 11,
    NSEnergyFormatterUnitKilojoule = 14,
    NSEnergyFormatterUnitKilocalorie = 7,
    NSEnergyFormatterUnitCalorie = 10
};

@interface NSLengthFormatter : NSFormatter
@property NSFormattingUnitStyle unitStyle;
@property NSInteger numberFormatterBehavior;
@property (readonly) NSLengthFormatterUnit forTargetSystem;
- (NSString *)stringFromValue:(double)value unit:(NSLengthFormatterUnit)unit;
- (NSString *)stringFromMeters:(double)value;
- (double)targetUnitFromMeters:(double)meters;
- (BOOL)getObjectValue:(out id *)obj
             forString:(NSString *)string
      errorDescription:(out NSString **)error;
@end

@interface NSMassFormatter : NSFormatter
@property NSFormattingUnitStyle unitStyle;
- (NSString *)stringFromValue:(double)value unit:(NSMassFormatterUnit)unit;
- (NSString *)stringFromKilograms:(double)value;
- (double)targetUnitFromKilograms:(double)kilograms;
@end

@interface NSEnergyFormatter : NSFormatter
@property NSFormattingUnitStyle unitStyle;
- (NSString *)stringFromValue:(double)value unit:(NSEnergyFormatterUnit)unit;
- (NSString *)stringFromJoules:(double)value;
- (double)targetUnitFromJoules:(double)joules;
@end
