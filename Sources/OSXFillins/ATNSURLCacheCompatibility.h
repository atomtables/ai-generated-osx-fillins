#import <Foundation/Foundation.h>

@interface NSURLCache (ATOSXFillins)
- (void)removeCachedResponsesSinceDate:(NSDate *)date;
- (void)storeCachedResponse:(NSCachedURLResponse *)response forDataTask:(NSURLSessionDataTask *)dataTask;
- (void)getCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask
                   completionHandler:(void (^)(NSCachedURLResponse *response))completionHandler;
- (void)removeCachedResponseForDataTask:(NSURLSessionDataTask *)dataTask;
@end
