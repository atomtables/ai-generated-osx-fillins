#import "ATNSDateFormatterCompatibility.h"

@implementation NSDateFormatter (ATOSXFillins)

- (void)setLocalizedDateFormatFromTemplate:(NSString *)dateFormatTemplate
{
    self.dateFormat = [NSDateFormatter dateFormatFromTemplate:dateFormatTemplate
                                                      options:0
                                                       locale:self.locale];
}

@end
