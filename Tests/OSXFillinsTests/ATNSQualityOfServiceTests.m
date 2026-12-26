#import <XCTest/XCTest.h>

#import "ATNSQualityOfService.h"

@interface ATNSQualityOfServiceTests : XCTestCase
@end

@implementation ATNSQualityOfServiceTests

- (void)testOperationQualityAndNameStorage
{
    NSOperation *operation = [[NSOperation alloc] init];
    operation.qualityOfService = NSQualityOfServiceUtility;
    operation.name = @"fillin";

    XCTAssertEqual(NSQualityOfServiceUtility, operation.qualityOfService);
    XCTAssertEqualObjects(@"fillin", operation.name);
}

- (void)testThreadAndTaskQualityStorage
{
    NSThread *thread = [NSThread mainThread];
    NSTask *task = [[NSTask alloc] init];

    thread.qualityOfService = NSQualityOfServiceBackground;
    task.qualityOfService = NSQualityOfServiceUserInitiated;

    XCTAssertEqual(NSQualityOfServiceBackground, thread.qualityOfService);
    XCTAssertEqual(NSQualityOfServiceUserInitiated, task.qualityOfService);
}

@end
