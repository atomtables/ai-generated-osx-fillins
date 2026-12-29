#import "ATNSURLSessionCompatibility.h"

#import "ATNSFoundationConstants.h"
#import <objc/runtime.h>

static char ATNSURLProtocolTaskAssociationKey;
static char ATNSURLSessionConfigDiscretionaryKey;
static char ATNSURLSessionConfigSharedContainerKey;
static char ATNSURLSessionTaskPriorityKey;

static NSURLRequest *ATSessionRequestForTask(NSURLSessionTask *task)
{
    if (task == nil) {
        return nil;
    }
    NSURLRequest *request = [task currentRequest];
    return request != nil ? request : [task originalRequest];
}

@implementation NSURLCredentialStorage (ATOSXFillins)

- (void)setCredential:(NSURLCredential *)credential
   forProtectionSpace:(NSURLProtectionSpace *)space
                 task:(NSURLSessionTask *)task
{
    (void)task;
    [self setCredential:credential forProtectionSpace:space];
}

- (void)removeCredential:(NSURLCredential *)credential
      forProtectionSpace:(NSURLProtectionSpace *)space
                 options:(NSDictionary *)options
                    task:(NSURLSessionTask *)task
{
    (void)options;
    (void)task;
    [self removeCredential:credential forProtectionSpace:space];
}

- (void)getCredentialsForProtectionSpace:(NSURLProtectionSpace *)space
                                    task:(NSURLSessionTask *)task
                       completionHandler:(void (^)(NSDictionary *credentials))completionHandler
{
    (void)task;
    if (completionHandler == nil) {
        return;
    }
    NSDictionary *credentials = [self credentialsForProtectionSpace:space];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        completionHandler(credentials);
    });
}

- (void)getDefaultCredentialForProtectionSpace:(NSURLProtectionSpace *)space
                                          task:(NSURLSessionTask *)task
                             completionHandler:(void (^)(NSURLCredential *credential))completionHandler
{
    (void)task;
    if (completionHandler == nil) {
        return;
    }
    NSURLCredential *credential = [self defaultCredentialForProtectionSpace:space];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        completionHandler(credential);
    });
}

- (void)setDefaultCredential:(NSURLCredential *)credential
          forProtectionSpace:(NSURLProtectionSpace *)space
                        task:(NSURLSessionTask *)task
{
    (void)task;
    [self setDefaultCredential:credential forProtectionSpace:space];
}

@end

@implementation NSURLProtocol (ATOSXFillins)

+ (BOOL)canInitWithTask:(NSURLSessionTask *)task
{
    NSURLRequest *request = ATSessionRequestForTask(task);
    if (request == nil) {
        return NO;
    }
    return [self canInitWithRequest:request];
}

- (instancetype)initWithTask:(NSURLSessionTask *)task
              cachedResponse:(NSCachedURLResponse *)cachedResponse
                      client:(id <NSURLProtocolClient>)client
{
    NSURLRequest *request = ATSessionRequestForTask(task);
    self = [self initWithRequest:request cachedResponse:cachedResponse client:client];
    if (self != nil) {
        objc_setAssociatedObject(self,
                                 &ATNSURLProtocolTaskAssociationKey,
                                 task,
                                 OBJC_ASSOCIATION_COPY_NONATOMIC);
    }
    return self;
}

- (NSURLSessionTask *)task
{
    return objc_getAssociatedObject(self, &ATNSURLProtocolTaskAssociationKey);
}

@end

@implementation NSURLSessionConfiguration (ATOSXFillins)

+ (NSURLSessionConfiguration *)backgroundSessionConfigurationWithIdentifier:(NSString *)identifier
{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return [self backgroundSessionConfiguration:identifier];
#pragma clang diagnostic pop
}

- (BOOL)isDiscretionary
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSURLSessionConfigDiscretionaryKey);
    return value != nil ? [value boolValue] : NO;
}

- (void)setDiscretionary:(BOOL)discretionary
{
    objc_setAssociatedObject(self,
                             &ATNSURLSessionConfigDiscretionaryKey,
                             @(discretionary),
                             OBJC_ASSOCIATION_RETAIN);
}

- (NSString *)sharedContainerIdentifier
{
    return objc_getAssociatedObject(self, &ATNSURLSessionConfigSharedContainerKey);
}

- (void)setSharedContainerIdentifier:(NSString *)sharedContainerIdentifier
{
    objc_setAssociatedObject(self,
                             &ATNSURLSessionConfigSharedContainerKey,
                             sharedContainerIdentifier,
                             OBJC_ASSOCIATION_COPY);
}

@end

@implementation NSURLSessionTask (ATOSXFillins)

- (float)priority
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSURLSessionTaskPriorityKey);
    return value != nil ? [value floatValue] : NSURLSessionTaskPriorityDefault;
}

- (void)setPriority:(float)priority
{
    float clamped = priority;
    if (clamped < 0.0f) clamped = 0.0f;
    if (clamped > 1.0f) clamped = 1.0f;
    objc_setAssociatedObject(self,
                             &ATNSURLSessionTaskPriorityKey,
                             @(clamped),
                             OBJC_ASSOCIATION_RETAIN);
}

@end

@implementation NSHTTPCookieStorage (ATOSXFillins)

- (void)removeCookiesSinceDate:(NSDate *)date
{
    if (date == nil) {
        return;
    }
    /* 10.9 NSHTTPCookie does not expose a creation date; remove session cookies and expired ones. */
    NSArray *snapshot = [[self cookies] copy];
    for (NSHTTPCookie *cookie in snapshot) {
        NSDate *expires = [cookie expiresDate];
        if (expires == nil || [expires compare:date] == NSOrderedAscending) {
            [self deleteCookie:cookie];
        }
    }
}

- (void)storeCookies:(NSArray *)cookies forTask:(NSURLSessionTask *)task
{
    NSURL *url = [ATSessionRequestForTask(task) URL];
    if (url != nil && cookies != nil) {
        [self setCookies:cookies forURL:url mainDocumentURL:url];
    }
}

- (void)getCookiesForTask:(NSURLSessionTask *)task
        completionHandler:(void (^)(NSArray *cookies))completionHandler
{
    if (completionHandler == nil) {
        return;
    }
    NSURL *url = [ATSessionRequestForTask(task) URL];
    NSArray *cookies = (url != nil) ? [self cookiesForURL:url] : @[];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        completionHandler(cookies);
    });
}

@end
