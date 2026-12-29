#import <Foundation/Foundation.h>

#import "ATCompatibilityMacros.h"
#import "ATNSFormatterCompatibility.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSDateComponentsFormatterUnitsStyle) {
    NSDateComponentsFormatterUnitsStylePositional  = 0,
    NSDateComponentsFormatterUnitsStyleAbbreviated = 1,
    NSDateComponentsFormatterUnitsStyleShort       = 2,
    NSDateComponentsFormatterUnitsStyleFull        = 3,
    NSDateComponentsFormatterUnitsStyleSpellOut    = 4,
};

typedef NS_OPTIONS(NSUInteger, NSDateComponentsFormatterZeroFormattingBehavior) {
    NSDateComponentsFormatterZeroFormattingBehaviorNone         = 0,
    NSDateComponentsFormatterZeroFormattingBehaviorDefault      = (1 << 0),
    NSDateComponentsFormatterZeroFormattingBehaviorDropLeading  = (1 << 1),
    NSDateComponentsFormatterZeroFormattingBehaviorDropMiddle   = (1 << 2),
    NSDateComponentsFormatterZeroFormattingBehaviorDropTrailing = (1 << 3),
    NSDateComponentsFormatterZeroFormattingBehaviorDropAll      =
        (NSDateComponentsFormatterZeroFormattingBehaviorDropLeading |
         NSDateComponentsFormatterZeroFormattingBehaviorDropMiddle |
         NSDateComponentsFormatterZeroFormattingBehaviorDropTrailing),
    NSDateComponentsFormatterZeroFormattingBehaviorPad          = (1 << 16),
};

typedef NS_ENUM(NSUInteger, NSDateIntervalFormatterStyle) {
    NSDateIntervalFormatterNoStyle     = 0,
    NSDateIntervalFormatterShortStyle  = 1,
    NSDateIntervalFormatterMediumStyle = 2,
    NSDateIntervalFormatterLongStyle   = 3,
    NSDateIntervalFormatterFullStyle   = 4,
};
#endif

@interface NSDateComponentsFormatter : NSFormatter
@property NSDateComponentsFormatterUnitsStyle unitsStyle;
@property NSCalendarUnit allowedUnits;
@property NSDateComponentsFormatterZeroFormattingBehavior zeroFormattingBehavior;
@property (copy) NSCalendar *calendar;
@property BOOL allowsFractionalUnits;
@property NSInteger maximumUnitCount;
@property BOOL collapsesLargestUnit;
@property BOOL includesApproximationPhrase;
@property BOOL includesTimeRemainingPhrase;
@property NSFormattingContext formattingContext;

- (NSString *)stringForObjectValue:(id)obj;
- (NSString *)stringFromDateComponents:(NSDateComponents *)components;
- (NSString *)stringFromDate:(NSDate *)startDate toDate:(NSDate *)endDate;
- (NSString *)stringFromTimeInterval:(NSTimeInterval)ti;
+ (NSString *)localizedStringFromDateComponents:(NSDateComponents *)components
                                     unitsStyle:(NSDateComponentsFormatterUnitsStyle)unitsStyle;
@end

@interface NSDateIntervalFormatter : NSFormatter
@property (copy) NSLocale *locale;
@property (copy) NSCalendar *calendar;
@property (copy) NSTimeZone *timeZone;
@property (copy) NSString *dateTemplate;
@property NSDateIntervalFormatterStyle dateStyle;
@property NSDateIntervalFormatterStyle timeStyle;

- (NSString *)stringFromDate:(NSDate *)fromDate toDate:(NSDate *)toDate;
@end
