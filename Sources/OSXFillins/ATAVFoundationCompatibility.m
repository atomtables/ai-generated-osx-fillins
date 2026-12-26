#import "ATAVFoundationCompatibility.h"

#import <objc/runtime.h>

static char ATAVAssetReaderResetRangesKey;
static char ATAVAssetReaderConfigurationFinalKey;

@implementation AVMetadataItem (ATOSXFillins)
+ (NSArray *)metadataItemsFromArray:(NSArray *)metadataItems
                   filteredByIdentifier:(NSString *)identifier
{
    NSMutableArray *matches = [NSMutableArray array];
    for (AVMetadataItem *item in metadataItems) {
        if ([[item identifier] isEqualToString:identifier]) [matches addObject:item];
    }
    return matches;
}
+ (NSString *)identifierForKey:(id)key keySpace:(NSString *)keySpace
{
    if ([key isKindOfClass:[NSString class]]) return key;
    return [NSString stringWithFormat:@"%@/%@", keySpace ?: @"", key ?: @""];
}
+ (NSString *)keySpaceForIdentifier:(NSString *)identifier
{
    if ([identifier rangeOfString:@"/"].location != NSNotFound) {
        return [[identifier componentsSeparatedByString:@"/"] firstObject];
    }
    return nil;
}
+ (id)keyForIdentifier:(NSString *)identifier
{
    NSArray *components = [identifier componentsSeparatedByString:@"/"];
    return [components lastObject];
}
@end

@implementation AVAssetReaderOutput (ATOSXFillins)
- (void)markConfigurationAsFinal
{
    objc_setAssociatedObject(self, &ATAVAssetReaderConfigurationFinalKey,
                             @YES, OBJC_ASSOCIATION_RETAIN);
}
- (void)resetForReadingTimeRanges:(NSArray *)timeRanges
{
    objc_setAssociatedObject(self, &ATAVAssetReaderResetRangesKey,
                             timeRanges, OBJC_ASSOCIATION_COPY);
}
@end
