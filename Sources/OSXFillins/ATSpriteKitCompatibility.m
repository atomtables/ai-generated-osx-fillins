#import "ATSpriteKitCompatibility.h"

@implementation SKShapeNode (ATOSXFillins)
+ (instancetype)shapeNodeWithEllipseOfSize:(CGSize)size
{
    CGRect rect = CGRectMake(-size.width / 2.0, -size.height / 2.0,
                             size.width, size.height);
    return [SKShapeNode shapeNodeWithEllipseInRect:rect];
}
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size
{
    CGRect rect = CGRectMake(-size.width / 2.0, -size.height / 2.0,
                             size.width, size.height);
    return [SKShapeNode shapeNodeWithRect:rect];
}
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size cornerRadius:(CGFloat)cornerRadius
{
    CGRect rect = CGRectMake(-size.width / 2.0, -size.height / 2.0,
                             size.width, size.height);
    return [SKShapeNode shapeNodeWithRect:rect cornerRadius:cornerRadius];
}
+ (instancetype)shapeNodeWithPath:(CGPathRef)path centered:(BOOL)centered
{
    SKShapeNode *node = [SKShapeNode shapeNodeWithPath:path];
    if (centered && path != NULL) {
        CGRect bounds = CGPathGetBoundingBox(path);
        CGAffineTransform transform = CGAffineTransformMakeTranslation(-CGRectGetMidX(bounds),
                                                                       -CGRectGetMidY(bounds));
        CGPathRef centeredPath = CGPathCreateCopyByTransformingPath(path, &transform);
        [node setPath:centeredPath];
        CGPathRelease(centeredPath);
    }
    return node;
}
@end

@implementation SKNode (ATOSXFillins)
- (NSArray *)objectForKeyedSubscript:(NSString *)name
{
    if (name == nil) return nil;
    NSMutableArray *matches = [NSMutableArray array];
    for (SKNode *child in [self children]) {
        if ([[child name] isEqualToString:name]) [matches addObject:child];
    }
    return matches;
}
@end
