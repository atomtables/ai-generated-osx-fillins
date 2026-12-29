#import "ATNSFileVersionCompatibility.h"

@implementation NSFileVersion (ATOSXFillins)

+ (void)getNonlocalVersionsOfItemAtURL:(NSURL *)url
                     completionHandler:(void (^)(NSArray *versions, NSError *error))completionHandler
{
    if (completionHandler == nil) {
        return;
    }
    NSError *error = nil;
    if (url == nil || ![url checkResourceIsReachableAndReturnError:&error]) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            completionHandler(nil, error ?: [NSError errorWithDomain:NSCocoaErrorDomain
                                                                code:NSFileReadNoSuchFileError
                                                            userInfo:nil]);
        });
        return;
    }

    /* OS X 10.9 has no iCloud Drive (bird) nonlocal version store; all versions are local. */
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        completionHandler(@[], nil);
    });
}

- (BOOL)hasLocalContents
{
    return [self URL] != nil;
}

- (BOOL)hasThumbnail
{
    return NO;
}

@end
