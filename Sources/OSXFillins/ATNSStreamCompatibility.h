#import <Foundation/Foundation.h>

@interface NSStream (ATOSXFillins)
+ (void)getStreamsToHostWithName:(NSString *)hostname
                            port:(NSInteger)port
                      inputStream:(NSInputStream **)inputStream
                     outputStream:(NSOutputStream **)outputStream;
@end
