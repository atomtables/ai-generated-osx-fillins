#import <SceneKit/SceneKit.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef CATransform3D SCNMatrix4;

typedef NS_ENUM(NSInteger, SCNActionTimingMode) {
    SCNActionTimingModeLinear     = 0,
    SCNActionTimingModeEaseIn     = 1,
    SCNActionTimingModeEaseOut    = 2,
    SCNActionTimingModeEaseInEaseOut = 3,
};

extern const SCNVector3 SCNVector3Zero;
extern const SCNVector4 SCNVector4Zero;
extern const SCNMatrix4 SCNMatrix4Identity;

BOOL SCNMatrix4EqualToMatrix4(SCNMatrix4 a, SCNMatrix4 b);
BOOL SCNMatrix4IsIdentity(SCNMatrix4 m);
SCNMatrix4 SCNMatrix4MakeTranslation(CGFloat tx, CGFloat ty, CGFloat tz);
SCNMatrix4 SCNMatrix4MakeScale(CGFloat sx, CGFloat sy, CGFloat sz);
SCNMatrix4 SCNMatrix4MakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z);
SCNMatrix4 SCNMatrix4Mult(SCNMatrix4 a, SCNMatrix4 b);
SCNMatrix4 SCNMatrix4Invert(SCNMatrix4 m);

@interface SCNAction : NSObject <NSCopying>
@property (nonatomic) NSTimeInterval duration;
@property (nonatomic) SCNActionTimingMode timingMode;
@property (nonatomic) CGFloat speed;
- (SCNAction *)reversedAction;

+ (SCNAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY z:(CGFloat)deltaZ duration:(NSTimeInterval)duration;
+ (SCNAction *)moveTo:(SCNVector3)location duration:(NSTimeInterval)duration;
+ (SCNAction *)rotateByX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration;
+ (SCNAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)duration;
+ (SCNAction *)fadeInWithDuration:(NSTimeInterval)sec;
+ (SCNAction *)fadeOutWithDuration:(NSTimeInterval)sec;
+ (SCNAction *)fadeOpacityTo:(CGFloat)opacity duration:(NSTimeInterval)sec;
+ (SCNAction *)waitForDuration:(NSTimeInterval)sec;
+ (SCNAction *)runBlock:(void (^)(SCNNode *node))block;
+ (SCNAction *)sequence:(NSArray *)actions;
+ (SCNAction *)group:(NSArray *)actions;
+ (SCNAction *)removeFromParentNode;
@end

@protocol SCNActionable <NSObject>
- (void)runAction:(SCNAction *)action;
- (void)runAction:(SCNAction *)action completionHandler:(void (^)(void))block;
- (void)runAction:(SCNAction *)action forKey:(NSString *)key;
- (void)runAction:(SCNAction *)action forKey:(NSString *)key completionHandler:(void (^)(void))block;
@property (nonatomic, readonly) BOOL hasActions;
- (SCNAction *)actionForKey:(NSString *)key;
- (void)removeAllActions;
- (void)removeActionForKey:(NSString *)key;
@end

@interface SCNNode (ATOSXFillins) <SCNActionable>
- (void)enumerateChildNodesUsingBlock:(void (^)(SCNNode *child, BOOL *stop))block;
@end
#endif
