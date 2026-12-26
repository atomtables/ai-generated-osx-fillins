#import "ATNSStreamCompatibility.h"

@implementation NSStream (ATOSXFillins)

+ (void)getStreamsToHostWithName:(NSString *)hostname
                            port:(NSInteger)port
                      inputStream:(NSInputStream **)inputStream
                     outputStream:(NSOutputStream **)outputStream
{
    if (inputStream != NULL) {
        *inputStream = nil;
    }
    if (outputStream != NULL) {
        *outputStream = nil;
    }

    NSHost *host = [NSHost hostWithName:hostname];
    if (host == nil) {
        return;
    }

    [NSStream getStreamsToHost:host
                          port:port
                   inputStream:inputStream
                  outputStream:outputStream];
}

@end
