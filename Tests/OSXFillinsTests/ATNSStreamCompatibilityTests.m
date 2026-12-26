#import <XCTest/XCTest.h>

#import "ATNSStreamCompatibility.h"

@interface ATNSStreamCompatibilityTests : XCTestCase
@end

@implementation ATNSStreamCompatibilityTests

- (void)testCreatesStreamsForLoopbackHost
{
    NSInputStream *inputStream = nil;
    NSOutputStream *outputStream = nil;

    [NSStream getStreamsToHostWithName:@"127.0.0.1"
                                  port:9
                           inputStream:&inputStream
                          outputStream:&outputStream];

    XCTAssertNotNil(inputStream);
    XCTAssertNotNil(outputStream);
}

@end
