#import "ATNSURLCompatibility.h"

@implementation NSURL (ATOSXFillins)

+ (instancetype)URLByResolvingAliasFileAtURL:(NSURL *)url
                                     options:(NSURLBookmarkResolutionOptions)options
                                       error:(NSError **)error
{
    if (url == nil) {
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFileReadNoSuchFileError
                                     userInfo:@{ NSLocalizedDescriptionKey : @"Alias file URL must not be nil." }];
        }
        return nil;
    }

    if ((options & NSURLBookmarkResolutionWithSecurityScope) != 0) {
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFeatureUnsupportedError
                                     userInfo:@{ NSLocalizedDescriptionKey : @"NSURLBookmarkResolutionWithSecurityScope is unsupported for URLByResolvingAliasFileAtURL:." }];
        }
        return nil;
    }

    NSNumber *isAlias = nil;
    if (![url getResourceValue:&isAlias forKey:NSURLIsAliasFileKey error:error]) {
        return nil;
    }
    if (![isAlias boolValue]) {
        return url;
    }

    NSData *bookmarkData = [NSURL bookmarkDataWithContentsOfURL:url error:error];
    if (bookmarkData == nil) {
        return nil;
    }

    BOOL isStale = NO;
    return [NSURL URLByResolvingBookmarkData:bookmarkData
                                     options:options
                               relativeToURL:nil
                         bookmarkDataIsStale:&isStale
                                       error:error];
}

- (BOOL)checkPromisedItemIsReachableAndReturnError:(NSError **)error
{
    return [self checkResourceIsReachableAndReturnError:error];
}

- (BOOL)getPromisedItemResourceValue:(id *)value
                              forKey:(NSString *)key
                               error:(NSError **)error
{
    if (value == NULL) {
        return NO;
    }
    *value = nil;
    return [self getResourceValue:value forKey:key error:error];
}

- (NSDictionary *)promisedItemResourceValuesForKeys:(NSArray *)keys
                                              error:(NSError **)error
{
    return [self resourceValuesForKeys:keys error:error];
}

@end
