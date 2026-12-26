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
                                     userInfo:nil];
        }
        return nil;
    }

    NSData *bookmark = [url bookmarkDataWithOptions:NSURLBookmarkCreationSuitableForBookmarkFile
                    includingResourceValuesForKeys:nil
                                     relativeToURL:nil
                                             error:error];
    if (bookmark == nil) {
        return [url URLByResolvingSymlinksInPath];
    }

    NSURL *resolved = [NSURL URLByResolvingBookmarkData:bookmark
                                                options:options
                                          relativeToURL:nil
                                    bookmarkDataIsStale:nil
                                                  error:error];
    return resolved != nil ? resolved : [url URLByResolvingSymlinksInPath];
}

- (BOOL)checkPromisedItemIsReachableAndReturnError:(NSError **)error
{
    BOOL reachable = [[NSFileManager defaultManager] fileExistsAtPath:[self path]];
    if (!reachable && error != NULL) {
        *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                     code:NSFileReadNoSuchFileError
                                 userInfo:@{ NSLocalizedDescriptionKey : @"Promised item is not reachable on OS X 10.9." }];
    }
    return reachable;
}

- (BOOL)getPromisedItemResourceValue:(id *)value
                              forKey:(NSString *)key
                               error:(NSError **)error
{
    if (value == NULL) return NO;
    *value = nil;
    return [self getResourceValue:value forKey:key error:error];
}

- (NSDictionary *)promisedItemResourceValuesForKeys:(NSArray *)keys
                                              error:(NSError **)error
{
    NSMutableDictionary *values = [NSMutableDictionary dictionary];
    for (NSString *key in keys) {
        id value = nil;
        if ([self getPromisedItemResourceValue:&value forKey:key error:error]) {
            if (value != nil) [values setObject:value forKey:key];
        }
    }
    return values;
}

@end
