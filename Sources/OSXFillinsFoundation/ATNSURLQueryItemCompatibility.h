#import <Foundation/Foundation.h>

@interface NSURLQueryItem : NSObject <NSSecureCoding, NSCopying>
@property (readonly) NSString *name;
@property (readonly) NSString *value;
- (instancetype)initWithName:(NSString *)name value:(NSString *)value;
+ (instancetype)queryItemWithName:(NSString *)name value:(NSString *)value;
@end

@interface NSURLComponents (ATOSXFillins)
@property (readonly, copy) NSString *string;
@property (copy) NSArray *queryItems;
@end
