#import "ATNSURLSessionCompatibility.h"

#import <objc/runtime.h>

static char ATNSURLProtocolTaskAssociationKey;

@implementation NSURLCredentialStorage (ATOSXFillins)
- (void)setCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space task:(NSURLSessionTask *)task
{
    [self setCredential:credential forProtectionSpace:space];
}
- (void)removeCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space options:(NSDictionary *)options task:(NSURLSessionTask *)task
{
    [self removeCredential:credential forProtectionSpace:space];
}
- (void)getCredentialsForProtectionSpace:(NSURLProtectionSpace *)space task:(NSURLSessionTask *)task
                       completionHandler:(void (^)(NSDictionary *credentials))completionHandler
{
    NSDictionary *credentials = [self credentialsForProtectionSpace:space];
    if (completionHandler != nil) completionHandler(credentials);
}
- (void)getDefaultCredentialForProtectionSpace:(NSURLProtectionSpace *)space task:(NSURLSessionTask *)task
                              completionHandler:(void (^)(NSURLCredential *credential))completionHandler
{
    NSURLCredential *credential = [self defaultCredentialForProtectionSpace:space];
    if (completionHandler != nil) completionHandler(credential);
}
- (void)setDefaultCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space task:(NSURLSessionTask *)task
{
    [self setDefaultCredential:credential forProtectionSpace:space];
}
@end

@implementation NSURLProtocol (ATOSXFillins)
+ (BOOL)canInitWithTask:(NSURLSessionTask *)task
{
    if (task == nil) return NO;
    return [self canInitWithRequest:[task currentRequest]];
}
- (instancetype)initWithTask:(NSURLSessionTask *)task
               cachedResponse:(NSCachedURLResponse *)cachedResponse
                       client:(id <NSURLProtocolClient>)client
{
    NSURLRequest *request = [task currentRequest];
    self = [self initWithRequest:request cachedResponse:cachedResponse client:client];
    if (self != nil) {
        objc_setAssociatedObject(self, &ATNSURLProtocolTaskAssociationKey, task, OBJC_ASSOCIATION_ASSIGN);
    }
    return self;
}
- (NSURLSessionTask *)task
{
    return objc_getAssociatedObject(self, &ATNSURLProtocolTaskAssociationKey);
}
@end
