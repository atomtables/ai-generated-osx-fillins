#import "ATNSFileCoordinatorCompatibility.h"

#import <objc/runtime.h>

static char ATNSFileCoordinatorPurposeKey;

@interface NSFileAccessIntent ()
@property (readwrite, copy) NSURL *URL;
@property (nonatomic) BOOL isWrite;
@property (nonatomic) NSFileCoordinatorReadingOptions readingOptions;
@property (nonatomic) NSFileCoordinatorWritingOptions writingOptions;
@end

@implementation NSFileAccessIntent

+ (instancetype)readingIntentWithURL:(NSURL *)url
                             options:(NSFileCoordinatorReadingOptions)options
{
    NSFileAccessIntent *intent = [[self alloc] init];
    intent.URL = url;
    intent.isWrite = NO;
    intent.readingOptions = options;
    return intent;
}

+ (instancetype)writingIntentWithURL:(NSURL *)url
                             options:(NSFileCoordinatorWritingOptions)options
{
    NSFileAccessIntent *intent = [[self alloc] init];
    intent.URL = url;
    intent.isWrite = YES;
    intent.writingOptions = options;
    return intent;
}

@end

@implementation NSFileCoordinator (ATOSXFillins)

- (NSString *)purposeIdentifier
{
    return objc_getAssociatedObject(self, &ATNSFileCoordinatorPurposeKey);
}

- (void)setPurposeIdentifier:(NSString *)purposeIdentifier
{
    objc_setAssociatedObject(self,
                             &ATNSFileCoordinatorPurposeKey,
                             purposeIdentifier,
                             OBJC_ASSOCIATION_COPY);
}

- (void)coordinateAccessWithIntents:(NSArray *)intents
                              queue:(NSOperationQueue *)queue
                         byAccessor:(void (^)(NSError *error))accessor
{
    if (accessor == nil) {
        return;
    }

    NSOperationQueue *callbackQueue = queue ?: [NSOperationQueue mainQueue];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSMutableArray *readURLs = [NSMutableArray array];
        NSMutableArray *readOptions = [NSMutableArray array];
        NSMutableArray *writeURLs = [NSMutableArray array];
        NSMutableArray *writeOptions = [NSMutableArray array];

        for (NSFileAccessIntent *intent in intents) {
            if ([intent URL] == nil) continue;
            if (intent.isWrite) {
                [writeURLs addObject:[intent URL]];
                [writeOptions addObject:@(intent.writingOptions)];
            } else {
                [readURLs addObject:[intent URL]];
                [readOptions addObject:@(intent.readingOptions)];
            }
        }

        NSError *error = nil;
        if ([writeURLs count] == 0 && [readURLs count] == 1) {
            [self coordinateReadingItemAtURL:readURLs[0]
                                     options:[readOptions[0] unsignedIntegerValue]
                                       error:&error
                                  byAccessor:^(NSURL *newURL) {
                ((NSFileAccessIntent *)intents[0]).URL = newURL;
                [callbackQueue addOperationWithBlock:^{ accessor(nil); }];
            }];
        } else if ([readURLs count] == 0 && [writeURLs count] == 1) {
            [self coordinateWritingItemAtURL:writeURLs[0]
                                     options:[writeOptions[0] unsignedIntegerValue]
                                       error:&error
                                  byAccessor:^(NSURL *newURL) {
                ((NSFileAccessIntent *)intents[0]).URL = newURL;
                [callbackQueue addOperationWithBlock:^{ accessor(nil); }];
            }];
        } else {
            [self prepareForReadingItemsAtURLs:readURLs
                                       options:0
                            writingItemsAtURLs:writeURLs
                                       options:0
                                         error:&error
                                    byAccessor:^(void (^completionHandler)(void)) {
                [callbackQueue addOperationWithBlock:^{
                    accessor(nil);
                    if (completionHandler != nil) {
                        completionHandler();
                    }
                }];
            }];
        }

        if (error != nil) {
            NSError *captured = error;
            [callbackQueue addOperationWithBlock:^{
                accessor(captured);
            }];
        }
    });
}

@end
