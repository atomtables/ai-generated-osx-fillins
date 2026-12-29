#import <Foundation/Foundation.h>

#import "ATCompatibilityMacros.h"

#if !AT_SDK_HAS_10_10
typedef NS_ENUM(NSInteger, NSURLRelationship) {
    NSURLRelationshipContains,
    NSURLRelationshipSame,
    NSURLRelationshipOther
};
#endif

@interface NSFileManager (ATOSXFillins)
- (BOOL)getRelationship:(NSURLRelationship *)outRelationship
      ofDirectoryAtURL:(NSURL *)directoryURL
            toItemAtURL:(NSURL *)otherURL
                  error:(NSError **)error;
- (BOOL)getRelationship:(NSURLRelationship *)outRelationship
          ofDirectory:(NSSearchPathDirectory)directory
             inDomain:(NSSearchPathDomainMask)domainMask
          toItemAtURL:(NSURL *)url
                error:(NSError **)error;
@end
