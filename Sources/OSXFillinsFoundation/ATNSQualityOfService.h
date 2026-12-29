#import <Foundation/Foundation.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSQualityOfService) {
    NSQualityOfServiceUserInteractive = 0x21,
    NSQualityOfServiceUserInitiated   = 0x19,
    NSQualityOfServiceUtility         = 0x11,
    NSQualityOfServiceBackground      = 0x09,
    NSQualityOfServiceDefault         = -1
};
#endif

@interface NSOperation (ATOSXFillinsQualityOfService)
@property NSQualityOfService qualityOfService;
@end

@interface NSOperationQueue (ATOSXFillinsQualityOfService)
@property NSQualityOfService qualityOfService;
@property (assign) dispatch_queue_t underlyingQueue;
@end

@interface NSThread (ATOSXFillinsQualityOfService)
@property NSQualityOfService qualityOfService;
@end

@interface NSTask (ATOSXFillinsQualityOfService)
@property NSQualityOfService qualityOfService;
@end
