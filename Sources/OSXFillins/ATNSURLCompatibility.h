#import <Foundation/Foundation.h>

@interface NSURL (ATOSXFillins)
+ (instancetype)URLByResolvingAliasFileAtURL:(NSURL *)url
                                     options:(NSURLBookmarkResolutionOptions)options
                                       error:(NSError **)error;
- (BOOL)checkPromisedItemIsReachableAndReturnError:(NSError **)error;
- (BOOL)getPromisedItemResourceValue:(id *)value
                              forKey:(NSString *)key
                               error:(NSError **)error;
- (NSDictionary *)promisedItemResourceValuesForKeys:(NSArray *)keys
                                              error:(NSError **)error;
@end
