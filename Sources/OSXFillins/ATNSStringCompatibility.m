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

+ (NSStringEncoding)stringEncodingForData:(NSData *)data
 encodingOptions:(NSDictionary *)options
 convertedString:(NSString **)convertedString
 usedLossyConversion:(BOOL *)usedLossyConversion
{
    if (usedLossyConversion != NULL) {
        *usedLossyConversion = NO;
    }
    if (convertedString != NULL) {
        *convertedString = nil;
    }
    if (data == nil) {
        return NSUTF8StringEncoding;
    }

    NSArray *suggested = [options objectForKey:NSStringEncodingDetectionSuggestedEncodingsKey];
    NSArray *disallowed = [options objectForKey:NSStringEncodingDetectionDisallowedEncodingsKey];
    NSArray *encodings = suggested != nil ? suggested : @[
        @((NSStringEncoding)NSUTF8StringEncoding),
        @((NSStringEncoding)NSUTF16BigEndianStringEncoding),
        @((NSStringEncoding)NSUTF16LittleEndianStringEncoding),
        @((NSStringEncoding)NSUnicodeStringEncoding),
        @((NSStringEncoding)NSISOLatin1StringEncoding),
        @((NSStringEncoding)NSWindowsCP1252StringEncoding),
        @((NSStringEncoding)NSASCIIStringEncoding)
    ];

    NSMutableSet *disallowedSet = [NSMutableSet set];
    if ([disallowed isKindOfClass:[NSArray class]]) {
        [disallowedSet addObjectsFromArray:disallowed];
    }

    for (NSNumber *encodingNumber in encodings) {
        NSStringEncoding encoding = [encodingNumber unsignedIntegerValue];
        if ([disallowedSet containsObject:encodingNumber]) {
            continue;
        }
        NSString *candidate = [[NSString alloc] initWithData:data encoding:encoding];
        if (candidate != nil) {
            NSString *roundTrip = [candidate dataUsingEncoding:encoding allowLossyConversion:NO] != nil ?
                candidate : nil;
            if (roundTrip != nil && convertedString != NULL) {
                *convertedString = candidate;
            }
            return encoding;
        }
    }

    NSNumber *lossyAllowed = [options objectForKey:NSStringEncodingDetectionAllowLossyKey];
    if ([lossyAllowed boolValue]) {
        NSString *candidate = [[NSString alloc] initWithData:data
                                                    encoding:NSWindowsCP1252StringEncoding];
        if (candidate != nil) {
            if (usedLossyConversion != NULL) {
                *usedLossyConversion = YES;
            }
            if (convertedString != NULL) {
                *convertedString = candidate;
            }
            return NSWindowsCP1252StringEncoding;
        }
    }

    if (convertedString != NULL) {
        *convertedString = @"";
    }
    return NSUTF8StringEncoding;
}

@end
