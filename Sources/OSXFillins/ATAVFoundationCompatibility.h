#import <AVFoundation/AVFoundation.h>

@interface AVMetadataItem (ATOSXFillins)
+ (NSArray *)metadataItemsFromArray:(NSArray *)metadataItems
                   filteredByIdentifier:(NSString *)identifier;
+ (NSString *)identifierForKey:(id)key keySpace:(NSString *)keySpace;
+ (NSString *)keySpaceForIdentifier:(NSString *)identifier;
+ (id)keyForIdentifier:(NSString *)identifier;
@end

@interface AVAssetReaderOutput (ATOSXFillins)
- (void)markConfigurationAsFinal;
- (void)resetForReadingTimeRanges:(NSArray *)timeRanges;
@end
