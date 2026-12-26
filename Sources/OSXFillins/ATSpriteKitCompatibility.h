#import <SpriteKit/SpriteKit.h>

@interface SKShapeNode (ATOSXFillins)
+ (instancetype)shapeNodeWithEllipseOfSize:(CGSize)size;
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size;
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size cornerRadius:(CGFloat)cornerRadius;
+ (instancetype)shapeNodeWithPath:(CGPathRef)path centered:(BOOL)centered;
@end

@interface SKNode (ATOSXFillins)
- (NSArray *)objectForKeyedSubscript:(NSString *)name;
@end
