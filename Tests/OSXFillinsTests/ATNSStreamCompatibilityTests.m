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

- (void)testBoundStreamsTransferData
{
    NSInputStream *inputStream = nil;
    NSOutputStream *outputStream = nil;
    [NSStream getBoundStreamsWithBufferSize:64
                                inputStream:&inputStream
                               outputStream:&outputStream];

    XCTAssertNotNil(inputStream);
    XCTAssertNotNil(outputStream);

    [inputStream open];
    [outputStream open];

    const uint8_t message[] = { 'o', 'k' };
    uint8_t receivedMessage[sizeof(message)] = { 0 };
    NSInteger bytesWritten = [outputStream write:message maxLength:sizeof(message)];
    NSInteger bytesRead = [inputStream read:receivedMessage maxLength:sizeof(receivedMessage)];

    XCTAssertEqual((NSInteger)sizeof(message), bytesWritten);
    XCTAssertEqual((NSInteger)sizeof(receivedMessage), bytesRead);
    XCTAssertEqual(message[0], receivedMessage[0]);
    XCTAssertEqual(message[1], receivedMessage[1]);

    [inputStream close];
    [outputStream close];
}

@end
