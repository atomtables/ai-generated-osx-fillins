#import "ATNSGeometryCompatibility.h"

#import <string.h>

const NSEdgeInsets NSEdgeInsetsZero = { 0.0, 0.0, 0.0, 0.0 };

BOOL NSEdgeInsetsEqual(NSEdgeInsets firstInsets, NSEdgeInsets secondInsets)
{
    return firstInsets.top == secondInsets.top &&
           firstInsets.left == secondInsets.left &&
           firstInsets.bottom == secondInsets.bottom &&
           firstInsets.right == secondInsets.right;
}

@implementation NSValue (ATOSXFillinsEdgeInsets)

+ (NSValue *)valueWithEdgeInsets:(NSEdgeInsets)insets
{
    return [NSValue value:&insets withObjCType:@encode(NSEdgeInsets)];
}

- (NSEdgeInsets)edgeInsetsValue
{
    if (strcmp([self objCType], @encode(NSEdgeInsets)) != 0) {
        [NSException raise:NSInvalidArgumentException
                    format:@"NSValue does not contain an NSEdgeInsets value."];
    }

    NSEdgeInsets insets = NSEdgeInsetsZero;
    [self getValue:&insets];
    return insets;
}

@end
