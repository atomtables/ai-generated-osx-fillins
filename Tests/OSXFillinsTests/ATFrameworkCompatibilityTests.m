#import <XCTest/XCTest.h>
#import <AVFoundation/AVFoundation.h>
#import <SpriteKit/SpriteKit.h>
#import <SceneKit/SceneKit.h>

#import "ATAVFoundationCompatibility.h"
#import "ATSpriteKitCompatibility.h"
#import "ATSceneKitCompatibility.h"
#import "ATCoreWLANCompatibility.h"

@interface ATFrameworkCompatibilityTests : XCTestCase
@end

@implementation ATFrameworkCompatibilityTests

- (void)testAVMetadataIdentifierRoundTrip
{
    NSString *identifier = [AVMetadataItem identifierForKey:@"title"
                                                   keySpace:@"common"];
    XCTAssertEqualObjects(@"common/title", identifier);
    XCTAssertEqualObjects(@"common", [AVMetadataItem keySpaceForIdentifier:identifier]);
    XCTAssertEqualObjects(@"title", [AVMetadataItem keyForIdentifier:identifier]);
}

- (void)testSpriteKitShapeSizeConstructors
{
    SKShapeNode *ellipse = [SKShapeNode shapeNodeWithEllipseOfSize:CGSizeMake(20, 10)];
    SKShapeNode *rectangle = [SKShapeNode shapeNodeWithRectOfSize:CGSizeMake(20, 10)
                                                    cornerRadius:3.0];
    XCTAssertNotNil(ellipse);
    XCTAssertNotNil(rectangle);

    SKScene *scene = [SKScene sceneWithSize:CGSizeMake(100, 100)];
    ellipse.name = @"shape_1";
    rectangle.name = @"shape_2";
    [scene addChild:ellipse];
    [scene addChild:rectangle];
    XCTAssertEqual([(NSArray *)scene[@"shape_.*"] count], (NSUInteger)2);
}

- (void)testCoreWLANCompatibilityClient
{
    CWWiFiClient *client = [CWWiFiClient sharedWiFiClient];
    XCTAssertNotNil(client);
    XCTAssertNotNil([CWWiFiClient interfaceNames]);
}

@end
