#import <Foundation/Foundation.h>

#if !defined(NSQualityOfServiceUserInteractive)
typedef NS_ENUM(NSInteger, NSQualityOfService) {
    NSQualityOfServiceUserInteractive = 33,
    NSQualityOfServiceUserInitiated = 25,
    NSQualityOfServiceUtility = 17,
    NSQualityOfServiceBackground = 9,
    NSQualityOfServiceDefault = -1
};
#endif

@interface NSOperation (ATOSXFillinsQualityOfService)
@property NSQualityOfService qualityOfService;
@property (copy) NSString *name;
@property (strong) dispatch_queue_t underlyingQueue;
@end

@interface NSThread (ATOSXFillinsQualityOfService)
@property NSQualityOfService qualityOfService;
@end

@interface NSTask (ATOSXFillinsQualityOfService)
@property NSQualityOfService qualityOfService;
@end
