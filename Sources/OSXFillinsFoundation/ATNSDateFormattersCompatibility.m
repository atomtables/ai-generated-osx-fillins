#import "ATNSDateFormattersCompatibility.h"

#import <math.h>

static NSString *ATComponentUnitName(NSCalendarUnit unit,
                                     NSInteger value,
                                     NSDateComponentsFormatterUnitsStyle style)
{
    BOOL singular = (labs(value) == 1);
    if (style == NSDateComponentsFormatterUnitsStyleAbbreviated) {
        switch (unit) {
            case NSCalendarUnitYear:        return @"y";
            case NSCalendarUnitMonth:       return @"mo";
            case NSCalendarUnitWeekOfMonth: return @"w";
            case NSCalendarUnitDay:         return @"d";
            case NSCalendarUnitHour:        return @"h";
            case NSCalendarUnitMinute:      return @"m";
            case NSCalendarUnitSecond:      return @"s";
            default:                        return @"";
        }
    }
    if (style == NSDateComponentsFormatterUnitsStyleShort) {
        switch (unit) {
            case NSCalendarUnitYear:        return singular ? @"yr" : @"yrs";
            case NSCalendarUnitMonth:       return singular ? @"mth" : @"mths";
            case NSCalendarUnitWeekOfMonth: return singular ? @"wk" : @"wks";
            case NSCalendarUnitDay:         return singular ? @"day" : @"days";
            case NSCalendarUnitHour:        return singular ? @"hr" : @"hrs";
            case NSCalendarUnitMinute:      return @"min";
            case NSCalendarUnitSecond:      return @"sec";
            default:                        return @"";
        }
    }
    switch (unit) {
        case NSCalendarUnitYear:        return singular ? @"year" : @"years";
        case NSCalendarUnitMonth:       return singular ? @"month" : @"months";
        case NSCalendarUnitWeekOfMonth: return singular ? @"week" : @"weeks";
        case NSCalendarUnitDay:         return singular ? @"day" : @"days";
        case NSCalendarUnitHour:        return singular ? @"hour" : @"hours";
        case NSCalendarUnitMinute:      return singular ? @"minute" : @"minutes";
        case NSCalendarUnitSecond:      return singular ? @"second" : @"seconds";
        default:                        return @"";
    }
}

static NSInteger ATComponentValue(NSDateComponents *c, NSCalendarUnit unit)
{
    switch (unit) {
        case NSCalendarUnitYear:        return [c year];
        case NSCalendarUnitMonth:       return [c month];
        case NSCalendarUnitWeekOfMonth: return [c weekOfMonth];
        case NSCalendarUnitDay:         return [c day];
        case NSCalendarUnitHour:        return [c hour];
        case NSCalendarUnitMinute:      return [c minute];
        case NSCalendarUnitSecond:      return [c second];
        default:                        return NSDateComponentUndefined;
    }
}

@implementation NSDateComponentsFormatter

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _unitsStyle = NSDateComponentsFormatterUnitsStylePositional;
        _allowedUnits = 0;
        _zeroFormattingBehavior = NSDateComponentsFormatterZeroFormattingBehaviorDefault;
        _calendar = [NSCalendar autoupdatingCurrentCalendar];
        _allowsFractionalUnits = NO;
        _maximumUnitCount = 0;
        _collapsesLargestUnit = NO;
        _includesApproximationPhrase = NO;
        _includesTimeRemainingPhrase = NO;
        _formattingContext = NSFormattingContextUnknown;
    }
    return self;
}

+ (NSString *)localizedStringFromDateComponents:(NSDateComponents *)components
                                     unitsStyle:(NSDateComponentsFormatterUnitsStyle)unitsStyle
{
    NSDateComponentsFormatter *formatter = [[NSDateComponentsFormatter alloc] init];
    formatter.unitsStyle = unitsStyle;
    return [formatter stringFromDateComponents:components];
}

- (NSString *)stringForObjectValue:(id)obj
{
    if (![obj isKindOfClass:[NSDateComponents class]]) {
        return nil;
    }
    return [self stringFromDateComponents:(NSDateComponents *)obj];
}

- (NSString *)stringFromDateComponents:(NSDateComponents *)components
{
    if (components == nil) {
        return nil;
    }

    NSCalendarUnit order[] = {
        NSCalendarUnitYear,
        NSCalendarUnitMonth,
        NSCalendarUnitWeekOfMonth,
        NSCalendarUnitDay,
        NSCalendarUnitHour,
        NSCalendarUnitMinute,
        NSCalendarUnitSecond,
    };
    NSUInteger count = sizeof(order) / sizeof(order[0]);

    NSMutableArray *entries = [NSMutableArray array];
    for (NSUInteger i = 0; i < count; i++) {
        NSCalendarUnit u = order[i];
        if (_allowedUnits != 0 && (_allowedUnits & u) == 0) {
            continue;
        }
        NSInteger val = ATComponentValue(components, u);
        if (val == NSDateComponentUndefined) {
            continue;
        }
        [entries addObject:@{ @"unit": @(u), @"value": @(val) }];
    }

    if ([entries count] == 0) {
        return @"0s";
    }

    BOOL isPositional = (_unitsStyle == NSDateComponentsFormatterUnitsStylePositional);
    BOOL isDefaultZero = (_zeroFormattingBehavior & NSDateComponentsFormatterZeroFormattingBehaviorDefault) != 0;
    BOOL dropLeading = (_zeroFormattingBehavior & NSDateComponentsFormatterZeroFormattingBehaviorDropLeading) != 0 || isDefaultZero;
    BOOL dropMiddle = (_zeroFormattingBehavior & NSDateComponentsFormatterZeroFormattingBehaviorDropMiddle) != 0 || (isDefaultZero && !isPositional);
    BOOL dropTrailing = (_zeroFormattingBehavior & NSDateComponentsFormatterZeroFormattingBehaviorDropTrailing) != 0 || (isDefaultZero && !isPositional);
    BOOL pad = (_zeroFormattingBehavior & NSDateComponentsFormatterZeroFormattingBehaviorPad) != 0 || (isDefaultZero && isPositional);

    /* Filter zeros according to zeroFormattingBehavior. */
    NSInteger firstNonZero = -1;
    NSInteger lastNonZero = -1;
    for (NSInteger i = 0; i < (NSInteger)[entries count]; i++) {
        if ([entries[i][@"value"] integerValue] != 0) {
            if (firstNonZero < 0) firstNonZero = i;
            lastNonZero = i;
        }
    }

    NSMutableArray *filtered = [NSMutableArray array];
    if (firstNonZero < 0) {
        [filtered addObject:[entries lastObject]];
    } else {
        for (NSInteger i = 0; i < (NSInteger)[entries count]; i++) {
            NSInteger val = [entries[i][@"value"] integerValue];
            if (val == 0) {
                if (i < firstNonZero && dropLeading) continue;
                if (i > firstNonZero && i < lastNonZero && dropMiddle) continue;
                if (i > lastNonZero && dropTrailing) continue;
            }
            [filtered addObject:entries[i]];
        }
    }

    if (_maximumUnitCount > 0 && (NSInteger)[filtered count] > _maximumUnitCount) {
        filtered = [[filtered subarrayWithRange:NSMakeRange(0, (NSUInteger)_maximumUnitCount)] mutableCopy];
    }

    NSNumberFormatter *spellFormatter = nil;
    if (_unitsStyle == NSDateComponentsFormatterUnitsStyleSpellOut) {
        spellFormatter = [[NSNumberFormatter alloc] init];
        [spellFormatter setNumberStyle:NSNumberFormatterSpellOutStyle];
    }

    NSMutableArray *parts = [NSMutableArray array];
    for (NSUInteger i = 0; i < [filtered count]; i++) {
        NSCalendarUnit u = (NSCalendarUnit)[filtered[i][@"unit"] unsignedIntegerValue];
        NSInteger val = [filtered[i][@"value"] integerValue];
        if (isPositional) {
            if (i > 0 && pad) {
                [parts addObject:[NSString stringWithFormat:@"%02ld", (long)labs(val)]];
            } else {
                [parts addObject:[NSString stringWithFormat:@"%ld", (long)val]];
            }
        } else if (_unitsStyle == NSDateComponentsFormatterUnitsStyleAbbreviated) {
            [parts addObject:[NSString stringWithFormat:@"%ld%@", (long)val, ATComponentUnitName(u, val, _unitsStyle)]];
        } else if (_unitsStyle == NSDateComponentsFormatterUnitsStyleSpellOut) {
            NSString *word = [spellFormatter stringFromNumber:@(val)] ?: [NSString stringWithFormat:@"%ld", (long)val];
            [parts addObject:[NSString stringWithFormat:@"%@ %@", word, ATComponentUnitName(u, val, _unitsStyle)]];
        } else {
            [parts addObject:[NSString stringWithFormat:@"%ld %@", (long)val, ATComponentUnitName(u, val, _unitsStyle)]];
        }
    }

    NSString *sep = isPositional ? @":" :
                    (_unitsStyle == NSDateComponentsFormatterUnitsStyleFull ||
                     _unitsStyle == NSDateComponentsFormatterUnitsStyleSpellOut) ? @", " : @" ";
    NSString *result = [parts componentsJoinedByString:sep];
    if (_includesApproximationPhrase) {
        result = [NSString stringWithFormat:@"About %@", result];
    }
    if (_includesTimeRemainingPhrase) {
        result = [NSString stringWithFormat:@"%@ remaining", result];
    }
    return result;
}

- (NSString *)stringFromDate:(NSDate *)startDate toDate:(NSDate *)endDate
{
    if (startDate == nil || endDate == nil) {
        return nil;
    }
    NSCalendar *cal = _calendar ?: [NSCalendar calendarWithIdentifier:NSGregorianCalendar];
    NSCalendarUnit units = _allowedUnits != 0 ? _allowedUnits :
        (NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay |
         NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond);
    NSDateComponents *components = [cal components:units fromDate:startDate toDate:endDate options:0];
    return [self stringFromDateComponents:components];
}

- (NSString *)stringFromTimeInterval:(NSTimeInterval)ti
{
    NSDate *start = [NSDate dateWithTimeIntervalSinceReferenceDate:0.0];
    NSDate *end = [NSDate dateWithTimeIntervalSinceReferenceDate:ti];
    return [self stringFromDate:start toDate:end];
}

@end

@implementation NSDateIntervalFormatter

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _locale = [NSLocale currentLocale];
        _calendar = [_locale objectForKey:NSLocaleCalendar];
        _timeZone = [NSTimeZone defaultTimeZone];
        _dateTemplate = @"";
        _dateStyle = NSDateIntervalFormatterNoStyle;
        _timeStyle = NSDateIntervalFormatterNoStyle;
    }
    return self;
}

- (NSString *)stringFromDate:(NSDate *)fromDate toDate:(NSDate *)toDate
{
    if (fromDate == nil || toDate == nil) {
        return nil;
    }
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setLocale:_locale ?: [NSLocale currentLocale]];
    if (_calendar != nil) {
        [formatter setCalendar:_calendar];
    }
    if (_timeZone != nil) {
        [formatter setTimeZone:_timeZone];
    }
    if (_dateTemplate != nil && [_dateTemplate length] > 0) {
        [formatter setDateFormat:[NSDateFormatter dateFormatFromTemplate:_dateTemplate
                                                                 options:0
                                                                  locale:[formatter locale]]];
    } else {
        [formatter setDateStyle:(NSDateFormatterStyle)_dateStyle];
        [formatter setTimeStyle:(NSDateFormatterStyle)_timeStyle];
    }

    NSString *startStr = [formatter stringFromDate:fromDate] ?: @"";
    NSString *endStr = [formatter stringFromDate:toDate] ?: @"";
    if ([startStr isEqualToString:endStr]) {
        return startStr;
    }
    return [NSString stringWithFormat:@"%@ - %@", startStr, endStr];
}

- (NSString *)stringForObjectValue:(id)obj
{
    (void)obj;
    return nil;
}

- (BOOL)getObjectValue:(out id *)obj forString:(NSString *)string errorDescription:(out NSString **)error
{
    (void)obj;
    (void)string;
    if (error != NULL) {
        *error = @"NSDateIntervalFormatter does not support parsing.";
    }
    return NO;
}

@end
