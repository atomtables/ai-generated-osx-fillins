#import <Foundation/Foundation.h>

@interface NSFileAccessIntent : NSObject
+ (instancetype)readingIntentWithURL:(NSURL *)url
                             options:(NSFileCoordinatorReadingOptions)options;
+ (instancetype)writingIntentWithURL:(NSURL *)url
                             options:(NSFileCoordinatorWritingOptions)options;
@property (readonly, copy) NSURL *URL;
@end

@interface NSFileCoordinator (ATOSXFillins)
@property (copy) NSString *purposeIdentifier;
- (void)coordinateAccessWithIntents:(NSArray *)intents
                              queue:(NSOperationQueue *)queue
                         byAccessor:(void (^)(NSError *error))accessor;
@end
