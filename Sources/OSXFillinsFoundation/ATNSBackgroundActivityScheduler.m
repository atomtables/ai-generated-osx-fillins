#import "ATNSBackgroundActivityScheduler.h"

@interface NSBackgroundActivityScheduler ()
@property (nonatomic, strong) dispatch_source_t timer;
@property (nonatomic, strong) id<NSObject> activityToken;
@property (atomic) BOOL invalidated;
@end

@implementation NSBackgroundActivityScheduler

- (instancetype)initWithIdentifier:(NSString *)identifier
{
    self = [super init];
    if (self != nil) {
        _identifier = [identifier copy] ?: @"";
        _qualityOfService = NSQualityOfServiceBackground;
        _repeats = NO;
        _interval = 0.0;
        _tolerance = 0.0;
        _invalidated = NO;
    }
    return self;
}

- (void)dealloc
{
    [self invalidate];
}

- (BOOL)shouldDefer
{
    return NO;
}

- (long)ATDispatchPriority
{
    switch (_qualityOfService) {
        case NSQualityOfServiceUserInteractive:
        case NSQualityOfServiceUserInitiated:
            return DISPATCH_QUEUE_PRIORITY_HIGH;
        case NSQualityOfServiceDefault:
            return DISPATCH_QUEUE_PRIORITY_DEFAULT;
        case NSQualityOfServiceUtility:
            return DISPATCH_QUEUE_PRIORITY_LOW;
        case NSQualityOfServiceBackground:
        default:
            return DISPATCH_QUEUE_PRIORITY_BACKGROUND;
    }
}

- (void)scheduleWithBlock:(void (^)(NSBackgroundActivityCompletionHandler completionHandler))block
{
    if (block == nil) {
        return;
    }
    [self invalidate];
    self.invalidated = NO;

    dispatch_queue_t queue = dispatch_get_global_queue([self ATDispatchPriority], 0);
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    if (timer == nil) {
        return;
    }

    NSTimeInterval delay = _interval > 0.0 ? _interval : 0.0;
    uint64_t intervalNS = _repeats && _interval > 0.0
        ? (uint64_t)(_interval * (double)NSEC_PER_SEC)
        : DISPATCH_TIME_FOREVER;
    uint64_t leewayNS = _tolerance > 0.0
        ? (uint64_t)(_tolerance * (double)NSEC_PER_SEC)
        : (uint64_t)(NSEC_PER_SEC / 10);

    dispatch_time_t start = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * (double)NSEC_PER_SEC));
    dispatch_source_set_timer(timer, start, intervalNS, leewayNS);

    __weak NSBackgroundActivityScheduler *weakSelf = self;
    dispatch_source_set_event_handler(timer, ^{
        NSBackgroundActivityScheduler *strongSelf = weakSelf;
        if (strongSelf == nil || strongSelf.invalidated) {
            return;
        }
        NSString *reason = [NSString stringWithFormat:@"NSBackgroundActivityScheduler:%@", strongSelf.identifier];
        id<NSObject> token = [[NSProcessInfo processInfo] beginActivityWithOptions:NSActivityBackground
                                                                            reason:reason];
        block(^(NSBackgroundActivityResult result) {
            (void)result;
            if (token != nil) {
                [[NSProcessInfo processInfo] endActivity:token];
            }
        });
        if (!strongSelf.repeats) {
            [strongSelf invalidate];
        }
    });

    self.timer = timer;
    dispatch_resume(timer);
}

- (void)invalidate
{
    self.invalidated = YES;
    if (_timer != nil) {
        dispatch_source_cancel(_timer);
        _timer = nil;
    }
    if (_activityToken != nil) {
        [[NSProcessInfo processInfo] endActivity:_activityToken];
        _activityToken = nil;
    }
}

@end
