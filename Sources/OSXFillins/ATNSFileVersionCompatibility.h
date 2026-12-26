#import <Foundation/Foundation.h>

@interface NSFileVersion (ATOSXFillins)
+ (void)getNonlocalVersionsOfItemAtURL:(NSURL *)url
                     completionHandler:(void (^)(NSArray *versions, NSError *error))completionHandler;
@property (readonly) BOOL hasLocalContents;
@property (readonly) BOOL hasThumbnail;
@end
