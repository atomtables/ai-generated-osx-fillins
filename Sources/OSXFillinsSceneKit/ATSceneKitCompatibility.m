#import "ATSceneKitCompatibility.h"

#import <objc/runtime.h>

#if !AT_SDK_HAS_10_10

const SCNVector3 SCNVector3Zero = { 0.0, 0.0, 0.0 };
const SCNVector4 SCNVector4Zero = { 0.0, 0.0, 0.0, 0.0 };
const SCNMatrix4 SCNMatrix4Identity = {
    1.0, 0.0, 0.0, 0.0,
    0.0, 1.0, 0.0, 0.0,
    0.0, 0.0, 1.0, 0.0,
    0.0, 0.0, 0.0, 1.0
};

BOOL SCNMatrix4EqualToMatrix4(SCNMatrix4 a, SCNMatrix4 b)
{
    return CATransform3DEqualToTransform(a, b);
}

BOOL SCNMatrix4IsIdentity(SCNMatrix4 m)
{
    return CATransform3DIsIdentity(m);
}

SCNMatrix4 SCNMatrix4MakeTranslation(CGFloat tx, CGFloat ty, CGFloat tz)
{
    return CATransform3DMakeTranslation(tx, ty, tz);
}

SCNMatrix4 SCNMatrix4MakeScale(CGFloat sx, CGFloat sy, CGFloat sz)
{
    return CATransform3DMakeScale(sx, sy, sz);
}

SCNMatrix4 SCNMatrix4MakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z)
{
    return CATransform3DMakeRotation(angle, x, y, z);
}

SCNMatrix4 SCNMatrix4Mult(SCNMatrix4 a, SCNMatrix4 b)
{
    return CATransform3DConcat(a, b);
}

SCNMatrix4 SCNMatrix4Invert(SCNMatrix4 m)
{
    return CATransform3DInvert(m);
}

@interface SCNAction ()
@property (nonatomic, copy) void (^applyBlock)(SCNNode *node);
@end

@implementation SCNAction

- (instancetype)init
{
    self = [super init];
    if (self != nil) {
        _duration = 0.0;
        _timingMode = SCNActionTimingModeLinear;
        _speed = 1.0;
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone
{
    SCNAction *copy = [[[self class] allocWithZone:zone] init];
    copy.duration = _duration;
    copy.timingMode = _timingMode;
    copy.speed = _speed;
    copy.applyBlock = _applyBlock;
    return copy;
}

- (SCNAction *)reversedAction
{
    return [self copy];
}

+ (SCNAction *)ATActionWithDuration:(NSTimeInterval)duration apply:(void (^)(SCNNode *node))block
{
    SCNAction *action = [[self alloc] init];
    action.duration = duration;
    action.applyBlock = block;
    return action;
}

+ (SCNAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY z:(CGFloat)deltaZ duration:(NSTimeInterval)duration
{
    return [self ATActionWithDuration:duration apply:^(SCNNode *node) {
        SCNVector3 p = [node position];
        [node setPosition:SCNVector3Make(p.x + deltaX, p.y + deltaY, p.z + deltaZ)];
    }];
}

+ (SCNAction *)moveTo:(SCNVector3)location duration:(NSTimeInterval)duration
{
    return [self ATActionWithDuration:duration apply:^(SCNNode *node) {
        [node setPosition:location];
    }];
}

+ (SCNAction *)rotateByX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration
{
    return [self ATActionWithDuration:duration apply:^(SCNNode *node) {
        CATransform3D t = [node transform];
        t = CATransform3DRotate(t, xAngle, 1.0, 0.0, 0.0);
        t = CATransform3DRotate(t, yAngle, 0.0, 1.0, 0.0);
        t = CATransform3DRotate(t, zAngle, 0.0, 0.0, 1.0);
        [node setTransform:t];
    }];
}

+ (SCNAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)duration
{
    return [self ATActionWithDuration:duration apply:^(SCNNode *node) {
        [node setScale:SCNVector3Make(scale, scale, scale)];
    }];
}

+ (SCNAction *)fadeInWithDuration:(NSTimeInterval)sec
{
    return [self fadeOpacityTo:1.0 duration:sec];
}

+ (SCNAction *)fadeOutWithDuration:(NSTimeInterval)sec
{
    return [self fadeOpacityTo:0.0 duration:sec];
}

+ (SCNAction *)fadeOpacityTo:(CGFloat)opacity duration:(NSTimeInterval)sec
{
    return [self ATActionWithDuration:sec apply:^(SCNNode *node) {
        [node setOpacity:opacity];
    }];
}

+ (SCNAction *)waitForDuration:(NSTimeInterval)sec
{
    return [self ATActionWithDuration:sec apply:nil];
}

+ (SCNAction *)runBlock:(void (^)(SCNNode *node))block
{
    return [self ATActionWithDuration:0.0 apply:block];
}

+ (SCNAction *)sequence:(NSArray *)actions
{
    NSTimeInterval total = 0.0;
    for (SCNAction *a in actions) {
        total += a.duration;
    }
    NSArray *copied = [actions copy];
    return [self ATActionWithDuration:total apply:^(SCNNode *node) {
        for (SCNAction *a in copied) {
            if (a.applyBlock != nil) a.applyBlock(node);
        }
    }];
}

+ (SCNAction *)group:(NSArray *)actions
{
    NSTimeInterval maxDuration = 0.0;
    for (SCNAction *a in actions) {
        if (a.duration > maxDuration) maxDuration = a.duration;
    }
    NSArray *copied = [actions copy];
    return [self ATActionWithDuration:maxDuration apply:^(SCNNode *node) {
        for (SCNAction *a in copied) {
            if (a.applyBlock != nil) a.applyBlock(node);
        }
    }];
}

+ (SCNAction *)removeFromParentNode
{
    return [self ATActionWithDuration:0.0 apply:^(SCNNode *node) {
        [node removeFromParentNode];
    }];
}

@end

static char ATSCNNodeActionsKey;

static void ATEnumerateNodeRecursive(SCNNode *parent, void (^block)(SCNNode *child, BOOL *stop), BOOL *stop)
{
    for (SCNNode *child in [parent childNodes]) {
        if (*stop) {
            return;
        }
        block(child, stop);
        if (*stop) {
            return;
        }
        ATEnumerateNodeRecursive(child, block, stop);
    }
}

@implementation SCNNode (ATOSXFillins)

- (NSMutableDictionary *)ATMutableActions
{
    NSMutableDictionary *actions = objc_getAssociatedObject(self, &ATSCNNodeActionsKey);
    if (actions == nil) {
        actions = [NSMutableDictionary dictionary];
        objc_setAssociatedObject(self, &ATSCNNodeActionsKey, actions, OBJC_ASSOCIATION_RETAIN);
    }
    return actions;
}

- (BOOL)hasActions
{
    NSMutableDictionary *actions = objc_getAssociatedObject(self, &ATSCNNodeActionsKey);
    return [actions count] > 0;
}

- (SCNAction *)actionForKey:(NSString *)key
{
    if (key == nil) {
        return nil;
    }
    NSMutableDictionary *actions = objc_getAssociatedObject(self, &ATSCNNodeActionsKey);
    return [actions objectForKey:key];
}

- (void)removeActionForKey:(NSString *)key
{
    if (key == nil) {
        return;
    }
    NSMutableDictionary *actions = objc_getAssociatedObject(self, &ATSCNNodeActionsKey);
    [actions removeObjectForKey:key];
}

- (void)removeAllActions
{
    NSMutableDictionary *actions = objc_getAssociatedObject(self, &ATSCNNodeActionsKey);
    [actions removeAllObjects];
}

- (void)runAction:(SCNAction *)action
{
    [self runAction:action forKey:nil completionHandler:nil];
}

- (void)runAction:(SCNAction *)action completionHandler:(void (^)(void))block
{
    [self runAction:action forKey:nil completionHandler:block];
}

- (void)runAction:(SCNAction *)action forKey:(NSString *)key
{
    [self runAction:action forKey:key completionHandler:nil];
}

- (void)runAction:(SCNAction *)action forKey:(NSString *)key completionHandler:(void (^)(void))block
{
    if (action == nil) {
        if (block != nil) block();
        return;
    }
    if (key != nil) {
        [[self ATMutableActions] setObject:action forKey:key];
    }

    NSTimeInterval duration = (action.speed > 0.0) ? (action.duration / action.speed) : 0.0;
    [SCNTransaction begin];
    [SCNTransaction setAnimationDuration:duration];
    if (action.applyBlock != nil) {
        action.applyBlock(self);
    }
    [SCNTransaction setCompletionBlock:^{
        if (key != nil) {
            [self removeActionForKey:key];
        }
        if (block != nil) {
            block();
        }
    }];
    [SCNTransaction commit];
}

- (void)enumerateChildNodesUsingBlock:(void (^)(SCNNode *child, BOOL *stop))block
{
    if (block == nil) {
        return;
    }
    BOOL stop = NO;
    ATEnumerateNodeRecursive(self, block, &stop);
}

@end

#endif
