#import "ATSceneKitCompatibility.h"

#import <objc/runtime.h>

static char ATSCNNodeActionsKey;

@implementation SCNNode (ATOSXFillins)
- (NSMutableDictionary *)ATActions
{
    NSMutableDictionary *actions = objc_getAssociatedObject(self, &ATSCNNodeActionsKey);
    if (actions == nil) {
        actions = [NSMutableDictionary dictionary];
        objc_setAssociatedObject(self, &ATSCNNodeActionsKey,
                                 actions, OBJC_ASSOCIATION_RETAIN);
    }
    return actions;
}
- (BOOL)hasActions
{
    return [[self ATActions] count] > 0;
}
- (SCNAction *)actionForKey:(NSString *)key
{
    return key == nil ? nil : [[self ATActions] objectForKey:key];
}
- (void)removeActionForKey:(NSString *)key
{
    if (key != nil) [[self ATActions] removeObjectForKey:key];
}
- (void)removeAllActions
{
    [[self ATActions] removeAllObjects];
}
- (void)runAction:(SCNAction *)action forKey:(NSString *)key
{
    [self runAction:action forKey:key completionHandler:nil];
}
- (void)runAction:(SCNAction *)action forKey:(NSString *)key completionHandler:(void (^)(void))completionHandler
{
    if (action == nil) return;
    if (key != nil) [[self ATActions] setObject:action forKey:key];
    [self runAction:action];
    if (completionHandler != nil) completionHandler();
}
- (void)enumerateChildNodesUsingBlock:(void (^)(SCNNode *child, BOOL *stop))block
{
    if (block == nil) return;
    BOOL stop = NO;
    for (SCNNode *child in [self childNodes]) {
        block(child, &stop);
        if (stop) break;
    }
}
@end
