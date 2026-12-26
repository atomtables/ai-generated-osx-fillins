#import "ATNSOperationCompatibility.h"

#import <objc/runtime.h>

static char ATNSOperationNameAssociationKey;

@implementation NSOperation (ATOSXFillins)

- (NSString *)name
{
    return objc_getAssociatedObject(self, &ATNSOperationNameAssociationKey);
}

- (void)setName:(NSString *)name
{
    objc_setAssociatedObject(self,
                             &ATNSOperationNameAssociationKey,
                             name,
                             OBJC_ASSOCIATION_COPY);
}

@end
