#import "ATNSQualityOfService.h"

#import <objc/runtime.h>

static char ATNSOperationQualityAssociationKey;
static char ATNSOperationUnderlyingQueueAssociationKey;
static char ATNSThreadQualityAssociationKey;
static char ATNSTaskQualityAssociationKey;

@implementation NSOperation (ATOSXFillinsQualityOfService)

- (NSQualityOfService)qualityOfService
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSOperationQualityAssociationKey);
    return value == nil ? NSQualityOfServiceDefault : (NSQualityOfService)[value integerValue];
}

- (void)setQualityOfService:(NSQualityOfService)qualityOfService
{
    objc_setAssociatedObject(self,
                             &ATNSOperationQualityAssociationKey,
                             @(qualityOfService),
                             OBJC_ASSOCIATION_RETAIN);
}

- (dispatch_queue_t)underlyingQueue
{
    return objc_getAssociatedObject(self, &ATNSOperationUnderlyingQueueAssociationKey);
}

- (void)setUnderlyingQueue:(dispatch_queue_t)underlyingQueue
{
    objc_setAssociatedObject(self,
                             &ATNSOperationUnderlyingQueueAssociationKey,
                             underlyingQueue,
                             OBJC_ASSOCIATION_RETAIN);
}

@end

@implementation NSThread (ATOSXFillinsQualityOfService)
- (NSQualityOfService)qualityOfService
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSThreadQualityAssociationKey);
    return value == nil ? NSQualityOfServiceDefault : (NSQualityOfService)[value integerValue];
}
- (void)setQualityOfService:(NSQualityOfService)qualityOfService
{
    objc_setAssociatedObject(self, &ATNSThreadQualityAssociationKey,
                             @(qualityOfService), OBJC_ASSOCIATION_RETAIN);
}
@end

@implementation NSTask (ATOSXFillinsQualityOfService)
- (NSQualityOfService)qualityOfService
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSTaskQualityAssociationKey);
    return value == nil ? NSQualityOfServiceDefault : (NSQualityOfService)[value integerValue];
}
- (void)setQualityOfService:(NSQualityOfService)qualityOfService
{
    objc_setAssociatedObject(self, &ATNSTaskQualityAssociationKey,
                             @(qualityOfService), OBJC_ASSOCIATION_RETAIN);
}
@end
