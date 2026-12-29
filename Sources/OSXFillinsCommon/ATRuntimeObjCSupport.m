#import "ATRuntimeSupport.h"

#import <Foundation/Foundation.h>
#import <stdlib.h>

BOOL ATAddInstanceMethodIfMissing(Class cls, SEL selector, IMP imp, const char *types)
{
    if (cls == Nil || selector == NULL || imp == NULL || types == NULL) {
        return NO;
    }
    if (class_getInstanceMethod(cls, selector) != NULL) {
        return NO;
    }
    return class_addMethod(cls, selector, imp, types);
}

BOOL ATAddClassMethodIfMissing(Class cls, SEL selector, IMP imp, const char *types)
{
    if (cls == Nil || selector == NULL || imp == NULL || types == NULL) {
        return NO;
    }
    Class metaClass = object_getClass(cls);
    if (metaClass == Nil || class_getInstanceMethod(metaClass, selector) != NULL) {
        return NO;
    }
    return class_addMethod(metaClass, selector, imp, types);
}

BOOL ATSwizzleInstanceMethod(Class cls, SEL originalSelector, SEL swizzledSelector)
{
    if (cls == Nil || originalSelector == NULL || swizzledSelector == NULL) {
        return NO;
    }
    Method originalMethod = class_getInstanceMethod(cls, originalSelector);
    Method swizzledMethod = class_getInstanceMethod(cls, swizzledSelector);
    if (originalMethod == NULL || swizzledMethod == NULL) {
        return NO;
    }

    BOOL didAdd = class_addMethod(cls,
                                  originalSelector,
                                  method_getImplementation(swizzledMethod),
                                  method_getTypeEncoding(swizzledMethod));
    if (didAdd) {
        class_replaceMethod(cls,
                            swizzledSelector,
                            method_getImplementation(originalMethod),
                            method_getTypeEncoding(originalMethod));
    } else {
        method_exchangeImplementations(originalMethod, swizzledMethod);
    }
    return YES;
}

BOOL ATSwizzleClassMethod(Class cls, SEL originalSelector, SEL swizzledSelector)
{
    if (cls == Nil) {
        return NO;
    }
    Class metaClass = object_getClass(cls);
    return ATSwizzleInstanceMethod(metaClass, originalSelector, swizzledSelector);
}

BOOL ATIsRunningPreYosemite(void)
{
    static BOOL initialized = NO;
    static BOOL isPreYosemite = NO;
    if (!initialized) {
        NSDictionary *plist = [NSDictionary dictionaryWithContentsOfFile:
                               @"/System/Library/CoreServices/SystemVersion.plist"];
        NSString *versionString = [plist objectForKey:@"ProductVersion"];
        long major = 0;
        long minor = 0;
        long patch = 0;
        if (versionString != nil &&
            ATParseOSVersionString([versionString UTF8String], &major, &minor, &patch)) {
            isPreYosemite = !ATIsOSVersionAtLeast(major, minor, patch, 10, 10, 0);
        }
        initialized = YES;
    }
    return isPreYosemite;
}
