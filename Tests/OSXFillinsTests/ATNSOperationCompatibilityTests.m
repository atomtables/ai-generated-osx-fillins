#import <XCTest/XCTest.h>

#import "ATNSOperationCompatibility.h"

@interface ATNSOperationCompatibilityTests : XCTestCase
@end

@implementation ATNSOperationCompatibilityTests

- (void)testNameCopiesValueAndCanBeCleared
{
    NSOperation *operation = [[NSOperation alloc] init];
    NSMutableString *name = [NSMutableString stringWithString:@"download"];

    operation.name = name;
    [name appendString:@"-updated"];

    XCTAssertEqualObjects(@"download", operation.name);
    operation.name = nil;
    XCTAssertNil(operation.name);
}

@end
