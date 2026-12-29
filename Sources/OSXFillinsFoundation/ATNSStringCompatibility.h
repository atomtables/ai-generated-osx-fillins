#import <Foundation/Foundation.h>

@interface NSString (ATOSXFillins)
- (BOOL)containsString:(NSString *)string;
- (BOOL)localizedCaseInsensitiveContainsString:(NSString *)string;
+ (NSStringEncoding)stringEncodingForData:(NSData *)data
                            encodingOptions:(NSDictionary *)options
                            convertedString:(NSString **)convertedString
                        usedLossyConversion:(BOOL *)usedLossyConversion;
@end
