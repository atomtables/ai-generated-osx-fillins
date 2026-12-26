#import <SceneKit/SceneKit.h>

@interface SCNNode (ATOSXFillins)
- (BOOL)hasActions;
- (SCNAction *)actionForKey:(NSString *)key;
- (void)removeActionForKey:(NSString *)key;
- (void)removeAllActions;
- (void)runAction:(SCNAction *)action forKey:(NSString *)key;
- (void)runAction:(SCNAction *)action forKey:(NSString *)key completionHandler:(void (^)(void))completionHandler;
- (void)enumerateChildNodesUsingBlock:(void (^)(SCNNode *child, BOOL *stop))block;
@end
