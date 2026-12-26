#import <Foundation/Foundation.h>

@interface NSURLCredentialStorage (ATOSXFillins)
- (void)setCredential:(NSURLCredential *)credential
    forProtectionSpace:(NSURLProtectionSpace *)space
                  task:(NSURLSessionTask *)task;
- (void)removeCredential:(NSURLCredential *)credential
      forProtectionSpace:(NSURLProtectionSpace *)space
                    options:(NSDictionary *)options
                      task:(NSURLSessionTask *)task;
- (void)getCredentialsForProtectionSpace:(NSURLProtectionSpace *)space
                                     task:(NSURLSessionTask *)task
                       completionHandler:(void (^)(NSDictionary *credentials))completionHandler;
- (void)getDefaultCredentialForProtectionSpace:(NSURLProtectionSpace *)space
                                          task:(NSURLSessionTask *)task
                              completionHandler:(void (^)(NSURLCredential *credential))completionHandler;
- (void)setDefaultCredential:(NSURLCredential *)credential
          forProtectionSpace:(NSURLProtectionSpace *)space
                         task:(NSURLSessionTask *)task;
@end

@interface NSURLProtocol (ATOSXFillins)
+ (BOOL)canInitWithTask:(NSURLSessionTask *)task;
- (instancetype)initWithTask:(NSURLSessionTask *)task
               cachedResponse:(NSCachedURLResponse *)cachedResponse
                       client:(id <NSURLProtocolClient>)client;
@property (readonly) NSURLSessionTask *task;
@end
