#import <Foundation/Foundation.h>

#import "ATNSFormatterCompatibility.h"

@interface NSDateFormatter (ATOSXFillins)
@property NSFormattingContext formattingContext;
- (void)setLocalizedDateFormatFromTemplate:(NSString *)dateFormatTemplate;
@end

@interface NSNumberFormatter (ATOSXFillins)
@property NSFormattingContext formattingContext;
@end

@interface NSByteCountFormatter (ATOSXFillins)
@property NSFormattingContext formattingContext;
@end
