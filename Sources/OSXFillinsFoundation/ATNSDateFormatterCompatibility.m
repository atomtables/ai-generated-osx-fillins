#import "ATNSDateFormatterCompatibility.h"

#import <objc/runtime.h>

static char ATFormattingContextKey;

@implementation NSDateFormatter (ATOSXFillins)

- (NSFormattingContext)formattingContext
{
    NSNumber *value = objc_getAssociatedObject(self, &ATFormattingContextKey);
    return value != nil ? (NSFormattingContext)[value integerValue] : NSFormattingContextUnknown;
}

- (void)setFormattingContext:(NSFormattingContext)formattingContext
{
    objc_setAssociatedObject(self, &ATFormattingContextKey, @(formattingContext), OBJC_ASSOCIATION_RETAIN);
}

- (void)setLocalizedDateFormatFromTemplate:(NSString *)dateFormatTemplate
{
    self.dateFormat = [NSDateFormatter dateFormatFromTemplate:dateFormatTemplate
                                                      options:0
                                                       locale:self.locale];
}

@end

@implementation NSNumberFormatter (ATOSXFillins)

- (NSFormattingContext)formattingContext
{
    NSNumber *value = objc_getAssociatedObject(self, &ATFormattingContextKey);
    return value != nil ? (NSFormattingContext)[value integerValue] : NSFormattingContextUnknown;
}

- (void)setFormattingContext:(NSFormattingContext)formattingContext
{
    objc_setAssociatedObject(self, &ATFormattingContextKey, @(formattingContext), OBJC_ASSOCIATION_RETAIN);
}

@end

@implementation NSByteCountFormatter (ATOSXFillins)

- (NSFormattingContext)formattingContext
{
    NSNumber *value = objc_getAssociatedObject(self, &ATFormattingContextKey);
    return value != nil ? (NSFormattingContext)[value integerValue] : NSFormattingContextUnknown;
}

- (void)setFormattingContext:(NSFormattingContext)formattingContext
{
    objc_setAssociatedObject(self, &ATFormattingContextKey, @(formattingContext), OBJC_ASSOCIATION_RETAIN);
}

@end
