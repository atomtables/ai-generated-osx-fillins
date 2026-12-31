#ifndef AT_COREVIDEO_COMPATIBILITY_H
#define AT_COREVIDEO_COMPATIBILITY_H

#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

extern const CFStringRef kCVPixelBufferPoolNameKey;
extern const CFStringRef kCVPixelFormatContainsYCbCr;

void CVPixelBufferPoolFlush(CVPixelBufferPoolRef pool, uint64_t options);

#if defined(__cplusplus)
}
#endif

#endif /* AT_COREVIDEO_COMPATIBILITY_H */
