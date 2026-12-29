#import "ATSpriteKitCompatibility.h"

@implementation SKShapeNode (ATOSXFillins)

+ (instancetype)shapeNodeWithPath:(CGPathRef)path
{
    SKShapeNode *node = [SKShapeNode node];
    if (path != NULL) {
        [node setPath:path];
    }
    return node;
}

+ (instancetype)shapeNodeWithPath:(CGPathRef)path centered:(BOOL)centered
{
    SKShapeNode *node = [SKShapeNode node];
    if (path == NULL) {
        return node;
    }
    if (centered) {
        CGRect bounds = CGPathGetBoundingBox(path);
        CGAffineTransform transform = CGAffineTransformMakeTranslation(-CGRectGetMidX(bounds),
                                                                       -CGRectGetMidY(bounds));
        CGPathRef centeredPath = CGPathCreateCopyByTransformingPath(path, &transform);
        [node setPath:centeredPath];
        CGPathRelease(centeredPath);
    } else {
        [node setPath:path];
    }
    return node;
}

+ (instancetype)shapeNodeWithRect:(CGRect)rect
{
    CGPathRef path = CGPathCreateWithRect(rect, NULL);
    SKShapeNode *node = [self shapeNodeWithPath:path];
    CGPathRelease(path);
    return node;
}

+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size
{
    CGRect rect = CGRectMake(-size.width / 2.0, -size.height / 2.0, size.width, size.height);
    return [self shapeNodeWithRect:rect];
}

+ (instancetype)shapeNodeWithRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius
{
    if (cornerRadius <= 0.0) {
        return [self shapeNodeWithRect:rect];
    }
    CGFloat maxRadius = MIN(CGRectGetWidth(rect), CGRectGetHeight(rect)) / 2.0;
    CGFloat r = MIN(cornerRadius, maxRadius);
    CGPathRef path = CGPathCreateWithRoundedRect(rect, r, r, NULL);
    SKShapeNode *node = [self shapeNodeWithPath:path];
    CGPathRelease(path);
    return node;
}

+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size cornerRadius:(CGFloat)cornerRadius
{
    CGRect rect = CGRectMake(-size.width / 2.0, -size.height / 2.0, size.width, size.height);
    return [self shapeNodeWithRect:rect cornerRadius:cornerRadius];
}

+ (instancetype)shapeNodeWithCircleOfRadius:(CGFloat)radius
{
    CGRect rect = CGRectMake(-radius, -radius, radius * 2.0, radius * 2.0);
    return [self shapeNodeWithEllipseInRect:rect];
}

+ (instancetype)shapeNodeWithEllipseInRect:(CGRect)rect
{
    CGPathRef path = CGPathCreateWithEllipseInRect(rect, NULL);
    SKShapeNode *node = [self shapeNodeWithPath:path];
    CGPathRelease(path);
    return node;
}

+ (instancetype)shapeNodeWithEllipseOfSize:(CGSize)size
{
    CGRect rect = CGRectMake(-size.width / 2.0, -size.height / 2.0, size.width, size.height);
    return [self shapeNodeWithEllipseInRect:rect];
}

+ (instancetype)shapeNodeWithPoints:(CGPoint *)points count:(size_t)numPoints
{
    SKShapeNode *node = [SKShapeNode node];
    if (points == NULL || numPoints == 0) {
        return node;
    }
    CGMutablePathRef path = CGPathCreateMutable();
    CGPathMoveToPoint(path, NULL, points[0].x, points[0].y);
    for (size_t i = 1; i < numPoints; i++) {
        CGPathAddLineToPoint(path, NULL, points[i].x, points[i].y);
    }
    [node setPath:path];
    CGPathRelease(path);
    return node;
}

@end

@implementation SKNode (ATOSXFillins)

- (NSArray *)objectForKeyedSubscript:(NSString *)name
{
    if (name == nil || [name length] == 0) {
        return @[];
    }
    NSMutableArray *matches = [NSMutableArray array];
    [self enumerateChildNodesWithName:name usingBlock:^(SKNode *node, __unused BOOL *stop) {
        [matches addObject:node];
    }];
    return matches;
}

@end
