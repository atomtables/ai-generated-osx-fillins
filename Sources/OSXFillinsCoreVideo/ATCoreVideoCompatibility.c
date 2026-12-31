#include "ATCoreVideoCompatibility.h"

/* OS X 10.10 CoreVideo constants referenced by VideoToolbox & MediaToolbox. */
const CFStringRef kCVPixelBufferPoolNameKey = CFSTR("Name");
const CFStringRef kCVPixelFormatContainsYCbCr = CFSTR("ContainsYCbCr");

/* OS X 10.10 CVPixelBufferPoolFlush: advisory pool trim; NULL-safe no-op on 10.9. */
void CVPixelBufferPoolFlush(CVPixelBufferPoolRef pool, uint64_t options)
{
    (void)pool;
    (void)options;
}
