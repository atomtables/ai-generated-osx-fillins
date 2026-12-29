#import "ATNSQualityOfService.h"

#import <objc/runtime.h>

static char ATNSOperationQualityAssociationKey;
static char ATNSOperationQueueQualityAssociationKey;
static char ATNSOperationQueueUnderlyingQueueAssociationKey;
static char ATNSThreadQualityAssociationKey;
static char ATNSTaskQualityAssociationKey;

static NSOperationQueuePriority ATQueuePriorityForQoS(NSQualityOfService qos)
{
    switch (qos) {
        case NSQualityOfServiceUserInteractive: return NSOperationQueuePriorityVeryHigh;
        case NSQualityOfServiceUserInitiated:   return NSOperationQueuePriorityHigh;
        case NSQualityOfServiceUtility:         return NSOperationQueuePriorityLow;
        case NSQualityOfServiceBackground:      return NSOperationQueuePriorityVeryLow;
        default:                                return NSOperationQueuePriorityNormal;
    }
}

static double ATThreadPriorityForQoS(NSQualityOfService qos)
{
    switch (qos) {
        case NSQualityOfServiceUserInteractive: return 0.9;
        case NSQualityOfServiceUserInitiated:   return 0.7;
        case NSQualityOfServiceUtility:         return 0.3;
        case NSQualityOfServiceBackground:      return 0.1;
        default:                                return 0.5;
    }
}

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
    [self setQueuePriority:ATQueuePriorityForQoS(qualityOfService)];
}

@end

@implementation NSOperationQueue (ATOSXFillinsQualityOfService)

- (NSQualityOfService)qualityOfService
{
    NSNumber *value = objc_getAssociatedObject(self, &ATNSOperationQueueQualityAssociationKey);
    return value == nil ? NSQualityOfServiceDefault : (NSQualityOfService)[value integerValue];
}

- (void)setQualityOfService:(NSQualityOfService)qualityOfService
{
    objc_setAssociatedObject(self,
                             &ATNSOperationQueueQualityAssociationKey,
                             @(qualityOfService),
                             OBJC_ASSOCIATION_RETAIN);
}

- (dispatch_queue_t)underlyingQueue
{
    return objc_getAssociatedObject(self, &ATNSOperationQueueUnderlyingQueueAssociationKey);
}

- (void)setUnderlyingQueue:(dispatch_queue_t)underlyingQueue
{
    objc_setAssociatedObject(self,
                             &ATNSOperationQueueUnderlyingQueueAssociationKey,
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
    objc_setAssociatedObject(self,
                             &ATNSThreadQualityAssociationKey,
                             @(qualityOfService),
                             OBJC_ASSOCIATION_RETAIN);
    [self setThreadPriority:ATThreadPriorityForQoS(qualityOfService)];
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
    objc_setAssociatedObject(self,
                             &ATNSTaskQualityAssociationKey,
                             @(qualityOfService),
                             OBJC_ASSOCIATION_RETAIN);
}

@end
