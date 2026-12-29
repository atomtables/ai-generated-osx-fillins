#import <AVFoundation/AVFoundation.h>

/* Representative OS X 10.10 AVMetadataIdentifiers constants */
extern NSString * const AVMetadataKeySpaceIcy;
extern NSString * const AVMetadataCommonIdentifierTitle;
extern NSString * const AVMetadataCommonIdentifierCreator;
extern NSString * const AVMetadataCommonIdentifierSubject;
extern NSString * const AVMetadataCommonIdentifierDescription;
extern NSString * const AVMetadataCommonIdentifierPublisher;
extern NSString * const AVMetadataCommonIdentifierContributor;
extern NSString * const AVMetadataCommonIdentifierCreationDate;
extern NSString * const AVMetadataCommonIdentifierLastModifiedDate;
extern NSString * const AVMetadataCommonIdentifierType;
extern NSString * const AVMetadataCommonIdentifierFormat;
extern NSString * const AVMetadataCommonIdentifierAssetIdentifier;
extern NSString * const AVMetadataCommonIdentifierSource;
extern NSString * const AVMetadataCommonIdentifierLanguage;
extern NSString * const AVMetadataCommonIdentifierRelation;
extern NSString * const AVMetadataCommonIdentifierLocation;
extern NSString * const AVMetadataCommonIdentifierCopyrights;
extern NSString * const AVMetadataCommonIdentifierAlbumName;
extern NSString * const AVMetadataCommonIdentifierAuthor;
extern NSString * const AVMetadataCommonIdentifierArtwork;
extern NSString * const AVMetadataCommonIdentifierArtist;
extern NSString * const AVMetadataCommonIdentifierMake;
extern NSString * const AVMetadataCommonIdentifierModel;
extern NSString * const AVMetadataCommonIdentifierSoftware;

@interface AVMetadataItem (ATOSXFillins)
@property (readonly, copy) NSString *identifier;
@property (readonly, copy) NSString *extendedLanguageTag;
@property (readonly, copy) NSString *dataType;
+ (NSArray *)metadataItemsFromArray:(NSArray *)metadataItems
               filteredByIdentifier:(NSString *)identifier;
+ (NSString *)identifierForKey:(id)key keySpace:(NSString *)keySpace;
+ (NSString *)keySpaceForIdentifier:(NSString *)identifier;
+ (id)keyForIdentifier:(NSString *)identifier;
@end

@interface AVAssetReaderOutput (ATOSXFillins)
@property (nonatomic) BOOL supportsRandomAccess;
- (void)markConfigurationAsFinal;
- (void)resetForReadingTimeRanges:(NSArray *)timeRanges;
@end
