#import "ATNSStreamCompatibility.h"

#import <limits.h>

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

+ (void)getBoundStreamsWithBufferSize:(NSUInteger)bufferSize
                          inputStream:(NSInputStream **)inputStream
                         outputStream:(NSOutputStream **)outputStream
{
    if (inputStream != NULL) {
        *inputStream = nil;
    }
    if (outputStream != NULL) {
        *outputStream = nil;
    }
    if (bufferSize > (NSUInteger)LONG_MAX) {
        NSLog(@"OSXFillins: bound stream buffer size exceeds the CFIndex range.");
        return;
    }

    CFReadStreamRef readStream = NULL;
    CFWriteStreamRef writeStream = NULL;
    CFStreamCreateBoundPair(kCFAllocatorDefault,
                            &readStream,
                            &writeStream,
                            (CFIndex)bufferSize);

    if (inputStream != NULL) {
        *inputStream = (__bridge_transfer NSInputStream *)readStream;
    } else if (readStream != NULL) {
        CFRelease(readStream);
    }
    if (outputStream != NULL) {
        *outputStream = (__bridge_transfer NSOutputStream *)writeStream;
    } else if (writeStream != NULL) {
        CFRelease(writeStream);
    }
}

@end
