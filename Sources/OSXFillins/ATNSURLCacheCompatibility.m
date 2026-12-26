#import "ATNSURLCacheCompatibility.h"

@implementation NSURLCache (ATOSXFillins)

- (void)removeCachedResponsesSinceDate:(NSDate *)date
{
    if (date == nil) {
        [self removeAllCachedResponses];
        return;
    }
    [self removeAllCachedResponses];
}

- (void)storeCachedResponse:(NSCachedURLResponse *)response
                forDataTask:(NSURLSessionDataTask *)dataTask
{
    NSURLRequest *request = [dataTask currentRequest];
    if (response != nil && request != nil) {
        [self storeCachedResponse:response forRequest:request];
    }
}

- (void)getCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask
                   completionHandler:(void (^)(NSCachedURLResponse *response))completionHandler
{
    NSCachedURLResponse *response = nil;
    NSURLRequest *request = [dataTask currentRequest];
    if (request != nil) {
        response = [self cachedResponseForRequest:request];
    }
    if (completionHandler != nil) {
        dispatch_async(dispatch_get_main_queue(), ^{
            completionHandler(response);
        });
    }
}

- (void)removeCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask
{
    NSURLRequest *request = [dataTask currentRequest];
    if (request != nil) {
        [self removeCachedResponseForRequest:request];
    }
}

@end
