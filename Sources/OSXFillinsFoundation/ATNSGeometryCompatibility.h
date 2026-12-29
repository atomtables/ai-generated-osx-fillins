#import <Foundation/Foundation.h>

#import "ATCompatibilityMacros.h"

#if !defined(NSEDGEINSETS_DEFINED) && !defined(APPKIT_EXTERN)
#define NSEDGEINSETS_DEFINED 1

typedef struct NSEdgeInsets {
    CGFloat top;
    CGFloat left;
    CGFloat bottom;
    CGFloat right;
} NSEdgeInsets;

NS_INLINE NSEdgeInsets NSEdgeInsetsMake(CGFloat top, CGFloat left, CGFloat bottom, CGFloat right)
{
    NSEdgeInsets insets;
    insets.top = top;
    insets.left = left;
    insets.bottom = bottom;
    insets.right = right;
    return insets;
}

#endif

FOUNDATION_EXPORT const NSEdgeInsets NSEdgeInsetsZero;
FOUNDATION_EXPORT BOOL NSEdgeInsetsEqual(NSEdgeInsets firstInsets, NSEdgeInsets secondInsets);

@interface NSValue (ATOSXFillinsEdgeInsets)
+ (NSValue *)valueWithEdgeInsets:(NSEdgeInsets)insets;
@property (readonly) NSEdgeInsets edgeInsetsValue;
@end
