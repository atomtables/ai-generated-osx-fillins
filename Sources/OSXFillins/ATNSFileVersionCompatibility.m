#import "ATNSFileVersionCompatibility.h"

#import <objc/runtime.h>

static char ATNSFileVersionLocalContentsKey;
static char ATNSFileVersionThumbnailKey;

@implementation NSFileVersion (ATOSXFillins)

+ (void)getNonlocalVersionsOfItemAtURL:(NSURL *)url
                     completionHandler:(void (^)(NSArray *versions, NSError *error))completionHandler
{
    NSError *error = nil;
    NSArray *otherVersions = [self otherVersionsOfItemAtURL:url error:&error];
    NSMutableArray *nonlocal = [NSMutableArray array];
    for (NSFileVersion *version in otherVersions) {
        if (![version isResolved]) {
            [nonlocal addObject:version];
        }
    }
    if (completionHandler != nil) {
        completionHandler(nonlocal, error);
    }
}

- (BOOL)hasLocalContents
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSFileVersionLocalContentsKey);
    if (value != nil) return [value boolValue];
    return [self URL] != nil;
}

- (BOOL)hasThumbnail
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSFileVersionThumbnailKey);
    return value != nil ? [value boolValue] : NO;
}

@end
