#import "ATNSStringCompatibility.h"

@implementation NSString (ATOSXFillins)

- (BOOL)containsString:(NSString *)string
{
    return [self rangeOfString:string].location != NSNotFound;
}

- (BOOL)localizedCaseInsensitiveContainsString:(NSString *)string
{
    NSRange range = NSMakeRange(0, [self length]);
    return [self rangeOfString:string
                       options:NSCaseInsensitiveSearch
                         range:range
                        locale:[NSLocale currentLocale]].location != NSNotFound;
}

@end
