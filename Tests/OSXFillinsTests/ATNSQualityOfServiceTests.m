#import <XCTest/XCTest.h>

#import "ATNSQualityOfService.h"

@interface ATNSQualityOfServiceTests : XCTestCase
@end

@implementation ATNSQualityOfServiceTests

- (void)testOperationAndQueueQualityOfService
{
    NSBlockOperation *op = [NSBlockOperation blockOperationWithBlock:^{}];
    op.qualityOfService = NSQualityOfServiceUserInitiated;
    XCTAssertEqual(op.qualityOfService, NSQualityOfServiceUserInitiated);

    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    queue.qualityOfService = NSQualityOfServiceUtility;
    dispatch_queue_t dq = dispatch_queue_create("com.atomtables.osxfillins.test", DISPATCH_QUEUE_SERIAL);
    queue.underlyingQueue = dq;
    XCTAssertEqual(queue.qualityOfService, NSQualityOfServiceUtility);
    XCTAssertEqual(queue.underlyingQueue, dq);
}

- (void)testThreadAndTaskQualityOfService
{
    NSThread *thread = [[NSThread alloc] init];
    thread.qualityOfService = NSQualityOfServiceBackground;
    XCTAssertEqual(thread.qualityOfService, NSQualityOfServiceBackground);

    NSTask *task = [[NSTask alloc] init];
    task.qualityOfService = NSQualityOfServiceUserInteractive;
    XCTAssertEqual(task.qualityOfService, NSQualityOfServiceUserInteractive);
}

@end
