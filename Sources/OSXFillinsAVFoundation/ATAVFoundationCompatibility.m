#import "ATAVFoundationCompatibility.h"

#import <objc/runtime.h>

NSString * const AVMetadataKeySpaceIcy = @"icy";

NSString * const AVMetadataCommonIdentifierTitle            = @"comn/title";
NSString * const AVMetadataCommonIdentifierCreator          = @"comn/creator";
NSString * const AVMetadataCommonIdentifierSubject          = @"comn/subject";
NSString * const AVMetadataCommonIdentifierDescription      = @"comn/description";
NSString * const AVMetadataCommonIdentifierPublisher        = @"comn/publisher";
NSString * const AVMetadataCommonIdentifierContributor      = @"comn/contributor";
NSString * const AVMetadataCommonIdentifierCreationDate     = @"comn/creationDate";
NSString * const AVMetadataCommonIdentifierLastModifiedDate = @"comn/lastModifiedDate";
NSString * const AVMetadataCommonIdentifierType             = @"comn/type";
NSString * const AVMetadataCommonIdentifierFormat           = @"comn/format";
NSString * const AVMetadataCommonIdentifierAssetIdentifier  = @"comn/identifier";
NSString * const AVMetadataCommonIdentifierSource           = @"comn/source";
NSString * const AVMetadataCommonIdentifierLanguage         = @"comn/language";
NSString * const AVMetadataCommonIdentifierRelation         = @"comn/relation";
NSString * const AVMetadataCommonIdentifierLocation         = @"comn/location";
NSString * const AVMetadataCommonIdentifierCopyrights       = @"comn/copyrights";
NSString * const AVMetadataCommonIdentifierAlbumName        = @"comn/albumName";
NSString * const AVMetadataCommonIdentifierAuthor           = @"comn/author";
NSString * const AVMetadataCommonIdentifierArtwork          = @"comn/artwork";
NSString * const AVMetadataCommonIdentifierArtist           = @"comn/artist";
NSString * const AVMetadataCommonIdentifierMake             = @"comn/make";
NSString * const AVMetadataCommonIdentifierModel            = @"comn/model";
NSString * const AVMetadataCommonIdentifierSoftware         = @"comn/software";

static char ATAVAssetReaderResetRangesKey;
static char ATAVAssetReaderConfigurationFinalKey;
static char ATAVAssetReaderRandomAccessKey;

@implementation AVMetadataItem (ATOSXFillins)

- (NSString *)identifier
{
    return [AVMetadataItem identifierForKey:[self key] keySpace:[self keySpace]];
}

- (NSString *)extendedLanguageTag
{
    return [[self locale] localeIdentifier];
}

- (NSString *)dataType
{
    id val = [self value];
    if ([val isKindOfClass:[NSString class]]) return @"com.apple.metadata.datatype.UTF-8";
    if ([val isKindOfClass:[NSData class]])   return @"com.apple.metadata.datatype.raw-data";
    if ([val isKindOfClass:[NSNumber class]]) return @"com.apple.metadata.datatype.float64";
    return nil;
}

+ (NSArray *)metadataItemsFromArray:(NSArray *)metadataItems
               filteredByIdentifier:(NSString *)identifier
{
    if (metadataItems == nil || identifier == nil) {
        return @[];
    }

    NSString *keySpace = [self keySpaceForIdentifier:identifier];
    id key = [self keyForIdentifier:identifier];

    NSMutableArray *matches = [NSMutableArray array];
    if (keySpace != nil && key != nil) {
        NSArray *direct = [self metadataItemsFromArray:metadataItems withKey:key keySpace:keySpace];
        [matches addObjectsFromArray:direct];
    }

    for (AVMetadataItem *item in metadataItems) {
        if ([[item identifier] isEqualToString:identifier] && ![matches containsObject:item]) {
            [matches addObject:item];
        }
    }
    return matches;
}

+ (NSString *)identifierForKey:(id)key keySpace:(NSString *)keySpace
{
    if (key == nil && keySpace == nil) {
        return nil;
    }
    NSString *keyString = nil;
    if ([key isKindOfClass:[NSString class]]) {
        keyString = (NSString *)key;
    } else if ([key respondsToSelector:@selector(stringValue)]) {
        keyString = [key stringValue];
    } else if (key != nil) {
        keyString = [key description];
    } else {
        keyString = @"";
    }
    return [NSString stringWithFormat:@"%@/%@", keySpace ?: @"", keyString];
}

+ (NSString *)keySpaceForIdentifier:(NSString *)identifier
{
    if (identifier == nil) {
        return nil;
    }
    NSRange slash = [identifier rangeOfString:@"/"];
    if (slash.location == NSNotFound) {
        return nil;
    }
    return [identifier substringToIndex:slash.location];
}

+ (id)keyForIdentifier:(NSString *)identifier
{
    if (identifier == nil) {
        return nil;
    }
    NSRange slash = [identifier rangeOfString:@"/"];
    if (slash.location == NSNotFound) {
        return identifier;
    }
    return [identifier substringFromIndex:slash.location + 1];
}

@end

@implementation AVAssetReaderOutput (ATOSXFillins)

- (BOOL)supportsRandomAccess
{
    NSNumber *val = objc_getAssociatedObject(self, &ATAVAssetReaderRandomAccessKey);
    return val != nil && [val boolValue];
}

- (void)setSupportsRandomAccess:(BOOL)supportsRandomAccess
{
    objc_setAssociatedObject(self,
                             &ATAVAssetReaderRandomAccessKey,
                             @(supportsRandomAccess),
                             OBJC_ASSOCIATION_RETAIN);
}

- (void)markConfigurationAsFinal
{
    objc_setAssociatedObject(self,
                             &ATAVAssetReaderConfigurationFinalKey,
                             @YES,
                             OBJC_ASSOCIATION_RETAIN);
}

- (void)resetForReadingTimeRanges:(NSArray *)timeRanges
{
    objc_setAssociatedObject(self,
                             &ATAVAssetReaderResetRangesKey,
                             timeRanges,
                             OBJC_ASSOCIATION_COPY);
}

@end
