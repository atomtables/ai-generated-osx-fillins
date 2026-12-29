#import "ATNSStringCompatibility.h"

#import "ATNSFoundationConstants.h"

@implementation NSString (ATOSXFillins)

- (BOOL)containsString:(NSString *)string
{
    if (string == nil || [string length] == 0) {
        return NO;
    }
    return [self rangeOfString:string].location != NSNotFound;
}

- (BOOL)localizedCaseInsensitiveContainsString:(NSString *)string
{
    if (string == nil || [string length] == 0) {
        return NO;
    }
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
        return 0;
    }
    if ([data length] == 0) {
        if (convertedString != NULL) {
            *convertedString = @"";
        }
        return NSUTF8StringEncoding;
    }

    NSArray *suggested = [options objectForKey:NSStringEncodingDetectionSuggestedEncodingsKey];
    NSArray *disallowed = [options objectForKey:NSStringEncodingDetectionDisallowedEncodingsKey];
    BOOL useOnlySuggested = [[options objectForKey:NSStringEncodingDetectionUseOnlySuggestedEncodingsKey] boolValue];
    NSNumber *lossyObj = [options objectForKey:NSStringEncodingDetectionAllowLossyKey];
    BOOL allowLossy = (lossyObj == nil) ? YES : [lossyObj boolValue];
    BOOL fromWindows = [[options objectForKey:NSStringEncodingDetectionFromWindowsKey] boolValue];

    NSMutableSet *disallowedSet = [NSMutableSet set];
    if ([disallowed isKindOfClass:[NSArray class]]) {
        [disallowedSet addObjectsFromArray:disallowed];
    }

    NSMutableArray *candidates = [NSMutableArray array];
    if ([suggested isKindOfClass:[NSArray class]]) {
        [candidates addObjectsFromArray:suggested];
    }
    if (!useOnlySuggested) {
        NSArray *defaults = fromWindows ? @[
            @((NSStringEncoding)NSUTF8StringEncoding),
            @((NSStringEncoding)NSUTF16LittleEndianStringEncoding),
            @((NSStringEncoding)NSUTF16BigEndianStringEncoding),
            @((NSStringEncoding)NSWindowsCP1252StringEncoding),
            @((NSStringEncoding)NSISOLatin1StringEncoding),
            @((NSStringEncoding)NSASCIIStringEncoding)
        ] : @[
            @((NSStringEncoding)NSUTF8StringEncoding),
            @((NSStringEncoding)NSUTF16BigEndianStringEncoding),
            @((NSStringEncoding)NSUTF16LittleEndianStringEncoding),
            @((NSStringEncoding)NSUnicodeStringEncoding),
            @((NSStringEncoding)NSISOLatin1StringEncoding),
            @((NSStringEncoding)NSWindowsCP1252StringEncoding),
            @((NSStringEncoding)NSMacOSRomanStringEncoding),
            @((NSStringEncoding)NSASCIIStringEncoding)
        ];
        for (NSNumber *enc in defaults) {
            if (![candidates containsObject:enc]) {
                [candidates addObject:enc];
            }
        }
    }

    /* Check UTF-16 / UTF-8 BOM first when not disallowed. */
    const uint8_t *bytes = (const uint8_t *)[data bytes];
    NSUInteger len = [data length];
    if (len >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF) {
        NSNumber *utf8 = @((NSStringEncoding)NSUTF8StringEncoding);
        if (![disallowedSet containsObject:utf8] &&
            (!useOnlySuggested || [candidates containsObject:utf8])) {
            NSString *decoded = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            if (decoded != nil) {
                if (convertedString != NULL) {
                    *convertedString = decoded;
                }
                return NSUTF8StringEncoding;
            }
        }
    }
    if (len >= 2 && ((bytes[0] == 0xFE && bytes[1] == 0xFF) || (bytes[0] == 0xFF && bytes[1] == 0xFE))) {
        NSStringEncoding bomEnc = (bytes[0] == 0xFE) ? NSUTF16BigEndianStringEncoding : NSUTF16LittleEndianStringEncoding;
        NSNumber *bomNum = @(bomEnc);
        if (![disallowedSet containsObject:bomNum] &&
            (!useOnlySuggested || [candidates containsObject:bomNum])) {
            NSString *decoded = [[NSString alloc] initWithData:data encoding:bomEnc];
            if (decoded != nil) {
                if (convertedString != NULL) {
                    *convertedString = decoded;
                }
                return bomEnc;
            }
        }
    }

    for (NSNumber *encodingNumber in candidates) {
        if ([disallowedSet containsObject:encodingNumber]) {
            continue;
        }
        NSStringEncoding encoding = [encodingNumber unsignedIntegerValue];
        NSString *candidate = [[NSString alloc] initWithData:data encoding:encoding];
        if (candidate != nil) {
            if (convertedString != NULL) {
                *convertedString = candidate;
            }
            return encoding;
        }
    }

    if (allowLossy) {
        NSNumber *fallback = @((NSStringEncoding)NSWindowsCP1252StringEncoding);
        if (![disallowedSet containsObject:fallback] &&
            (!useOnlySuggested || [candidates containsObject:fallback])) {
            NSString *candidate = [[NSString alloc] initWithData:data encoding:NSWindowsCP1252StringEncoding];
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
    }

    return 0;
}

@end
