#import <XCTest/XCTest.h>

#import "ATNSFileManagerCompatibility.h"

@interface ATNSFileManagerCompatibilityTests : XCTestCase
@property (nonatomic, copy) NSString *temporaryDirectoryPath;
@end

@implementation ATNSFileManagerCompatibilityTests

- (void)setUp
{
    [super setUp];
    NSString *directoryName = [[NSUUID UUID] UUIDString];
    self.temporaryDirectoryPath = [NSTemporaryDirectory() stringByAppendingPathComponent:directoryName];
}

- (void)tearDown
{
    [[NSFileManager defaultManager] removeItemAtPath:self.temporaryDirectoryPath error:nil];
    [super tearDown];
}

- (void)testRelationshipReportsSameContainedAndOtherItems
{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSError *error = nil;
    NSURL *rootURL = [NSURL fileURLWithPath:[self.temporaryDirectoryPath stringByAppendingPathComponent:@"root"] isDirectory:YES];
    NSURL *nestedDirectoryURL = [rootURL URLByAppendingPathComponent:@"nested" isDirectory:YES];
    NSURL *containedFileURL = [nestedDirectoryURL URLByAppendingPathComponent:@"item.txt"];
    NSURL *outsideFileURL = [NSURL fileURLWithPath:[self.temporaryDirectoryPath stringByAppendingPathComponent:@"outside.txt"]];

    XCTAssertTrue([fileManager createDirectoryAtURL:nestedDirectoryURL
                        withIntermediateDirectories:YES
                                         attributes:nil
                                              error:&error], @"%@", error);
    XCTAssertTrue([@"data" writeToURL:containedFileURL
                           atomically:YES
                             encoding:NSUTF8StringEncoding
                                error:&error], @"%@", error);
    XCTAssertTrue([@"data" writeToURL:outsideFileURL
                           atomically:YES
                             encoding:NSUTF8StringEncoding
                                error:&error], @"%@", error);

    NSURLRelationship relationship = NSURLRelationshipOther;
    XCTAssertTrue([fileManager getRelationship:&relationship
                                ofDirectoryAtURL:nestedDirectoryURL
                                       toItemAtURL:nestedDirectoryURL
                                             error:&error], @"%@", error);
    XCTAssertEqual(NSURLRelationshipSame, relationship);

    XCTAssertTrue([fileManager getRelationship:&relationship
                                ofDirectoryAtURL:rootURL
                                       toItemAtURL:containedFileURL
                                             error:&error], @"%@", error);
    XCTAssertEqual(NSURLRelationshipContains, relationship);

    XCTAssertTrue([fileManager getRelationship:&relationship
                                ofDirectoryAtURL:rootURL
                                       toItemAtURL:outsideFileURL
                                             error:&error], @"%@", error);
    XCTAssertEqual(NSURLRelationshipOther, relationship);
}

- (void)testNonDirectoryIsReportedAsOther
{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSError *error = nil;
    NSURL *fileURL = [NSURL fileURLWithPath:self.temporaryDirectoryPath];
    XCTAssertTrue([@"data" writeToURL:fileURL
                           atomically:YES
                             encoding:NSUTF8StringEncoding
                                error:&error], @"%@", error);

    NSURLRelationship relationship = NSURLRelationshipSame;
    XCTAssertTrue([fileManager getRelationship:&relationship
                                ofDirectoryAtURL:fileURL
                                       toItemAtURL:fileURL
                                             error:&error], @"%@", error);
    XCTAssertEqual(NSURLRelationshipOther, relationship);
}

- (void)testSearchPathRelationshipResolvesDirectory
{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSURL *itemURL = [NSURL fileURLWithPath:NSTemporaryDirectory() isDirectory:YES];
    NSURLRelationship relationship = NSURLRelationshipContains;
    NSError *error = nil;

    XCTAssertTrue([fileManager getRelationship:&relationship
                                  ofDirectory:NSCachesDirectory
                                     inDomain:NSUserDomainMask
                                  toItemAtURL:itemURL
                                        error:&error], @"%@", error);
    XCTAssertEqual(NSURLRelationshipOther, relationship);
}

@end
