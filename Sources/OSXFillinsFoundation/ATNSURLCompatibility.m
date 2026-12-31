#import "ATNSURLCompatibility.h"

#import <CoreServices/CoreServices.h>
#import <objc/runtime.h>

static NSString * const ATQuarantineKeyName = @"NSURLQuarantinePropertiesKey";

@implementation NSURL (ATOSXFillins)

+ (void)load
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class cls = [NSURL class];
        Method origGet = class_getInstanceMethod(cls, @selector(getResourceValue:forKey:error:));
        Method swizGet = class_getInstanceMethod(cls, @selector(at_getResourceValue:forKey:error:));
        if (origGet != NULL && swizGet != NULL) {
            method_exchangeImplementations(origGet, swizGet);
        }
        Method origSet = class_getInstanceMethod(cls, @selector(setResourceValue:forKey:error:));
        Method swizSet = class_getInstanceMethod(cls, @selector(at_setResourceValue:forKey:error:));
        if (origSet != NULL && swizSet != NULL) {
            method_exchangeImplementations(origSet, swizSet);
        }
    });
}

- (BOOL)at_getResourceValue:(out id *)value forKey:(NSString *)key error:(out NSError **)error
{
    if ([key isEqualToString:ATQuarantineKeyName] && [self isFileURL]) {
        if (value != NULL) {
            *value = nil;
        }
        FSRef fsRef;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        if (!CFURLGetFSRef((__bridge CFURLRef)self, &fsRef)) {
            if (error != NULL) {
                *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                             code:NSFileReadNoSuchFileError
                                         userInfo:nil];
            }
            return NO;
        }
        CFTypeRef props = NULL;
        OSStatus st = LSCopyItemAttribute(&fsRef, kLSRolesAll, kLSItemQuarantineProperties, &props);
#pragma clang diagnostic pop
        if (st == noErr) {
            if (value != NULL) {
                *value = (props != NULL) ? CFBridgingRelease(props) : nil;
            } else if (props != NULL) {
                CFRelease(props);
            }
            return YES;
        }
        if (st == kLSAttributeNotFoundErr) {
            return YES;
        }
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:st userInfo:nil];
        }
        return NO;
    }
    return [self at_getResourceValue:value forKey:key error:error];
}

- (BOOL)at_setResourceValue:(id)value forKey:(NSString *)key error:(out NSError **)error
{
    if ([key isEqualToString:ATQuarantineKeyName] && [self isFileURL]) {
        FSRef fsRef;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        if (!CFURLGetFSRef((__bridge CFURLRef)self, &fsRef)) {
            if (error != NULL) {
                *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                             code:NSFileNoSuchFileError
                                         userInfo:nil];
            }
            return NO;
        }
        CFTypeRef cfVal = (value == nil || value == [NSNull null]) ? NULL : (__bridge CFTypeRef)value;
        OSStatus st = LSSetItemAttribute(&fsRef, kLSRolesAll, kLSItemQuarantineProperties, cfVal);
#pragma clang diagnostic pop
        if (st == noErr) {
            return YES;
        }
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:st userInfo:nil];
        }
        return NO;
    }
    return [self at_setResourceValue:value forKey:key error:error];
}

+ (instancetype)URLByResolvingAliasFileAtURL:(NSURL *)url
                                     options:(NSURLBookmarkResolutionOptions)options
                                       error:(NSError **)error
{
    if (url == nil) {
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFileReadNoSuchFileError
                                     userInfo:@{ NSLocalizedDescriptionKey : @"Alias file URL must not be nil." }];
        }
        return nil;
    }

    if ((options & NSURLBookmarkResolutionWithSecurityScope) != 0) {
        if (error != NULL) {
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFeatureUnsupportedError
                                     userInfo:@{ NSLocalizedDescriptionKey : @"NSURLBookmarkResolutionWithSecurityScope is unsupported for URLByResolvingAliasFileAtURL:." }];
        }
        return nil;
    }

    NSNumber *isAlias = nil;
    if (![url getResourceValue:&isAlias forKey:NSURLIsAliasFileKey error:error]) {
        return nil;
    }
    if (![isAlias boolValue]) {
        return url;
    }

    NSData *bookmarkData = [NSURL bookmarkDataWithContentsOfURL:url error:error];
    if (bookmarkData == nil) {
        return nil;
    }

    BOOL isStale = NO;
    return [NSURL URLByResolvingBookmarkData:bookmarkData
                                     options:options
                               relativeToURL:nil
                         bookmarkDataIsStale:&isStale
                                       error:error];
}

- (BOOL)checkPromisedItemIsReachableAndReturnError:(NSError **)error
{
    return [self checkResourceIsReachableAndReturnError:error];
}

- (BOOL)getPromisedItemResourceValue:(id *)value
                              forKey:(NSString *)key
                               error:(NSError **)error
{
    if (value == NULL) {
        return NO;
    }
    *value = nil;
    return [self getResourceValue:value forKey:key error:error];
}

- (NSDictionary *)promisedItemResourceValuesForKeys:(NSArray *)keys
                                              error:(NSError **)error
{
    return [self resourceValuesForKeys:keys error:error];
}

@end
