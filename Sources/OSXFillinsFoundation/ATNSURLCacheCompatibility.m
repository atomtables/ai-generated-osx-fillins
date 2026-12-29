#import "ATNSURLCacheCompatibility.h"

static NSURLRequest *ATRequestForTask(NSURLSessionTask *task)
{
    if (task == nil) {
        return nil;
    }
    NSURLRequest *request = [task currentRequest];
    return request != nil ? request : [task originalRequest];
}

@implementation NSURLCache (ATOSXFillins)

- (void)removeCachedResponsesSinceDate:(NSDate *)date
{
    (void)date;
    /* 10.9 NSURLCache does not expose per-entry creation timestamps, so clear all entries. */
    [self removeAllCachedResponses];
}

- (void)storeCachedResponse:(NSCachedURLResponse *)response
                forDataTask:(NSURLSessionDataTask *)dataTask
{
    NSURLRequest *request = ATRequestForTask(dataTask);
    if (response != nil && request != nil) {
        [self storeCachedResponse:response forRequest:request];
    }
}

- (void)getCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask
                   completionHandler:(void (^)(NSCachedURLResponse *response))completionHandler
{
    NSCachedURLResponse *response = nil;
    NSURLRequest *request = ATRequestForTask(dataTask);
    if (request != nil) {
        response = [self cachedResponseForRequest:request];
    }
    if (completionHandler != nil) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            completionHandler(response);
        });
    }
}

- (void)removeCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask
{
    NSURLRequest *request = ATRequestForTask(dataTask);
    if (request != nil) {
        [self removeCachedResponseForRequest:request];
    }
}

@end
