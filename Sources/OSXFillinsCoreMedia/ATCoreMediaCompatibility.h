#ifndef AT_COREMEDIA_COMPATIBILITY_H
#define AT_COREMEDIA_COMPATIBILITY_H

#include <CoreMedia/CoreMedia.h>

#if defined(__cplusplus)
extern "C" {
#endif

/* OS X 10.10 CoreMedia CMSampleBuffer convenience creators */
OSStatus CMSampleBufferCreateReady(CFAllocatorRef allocator,
                                   CMBlockBufferRef dataBuffer,
                                   CMFormatDescriptionRef formatDescription,
                                   CMItemCount numSamples,
                                   CMItemCount numSampleTimingEntries,
                                   const CMSampleTimingInfo *sampleTimingArray,
                                   CMItemCount numSampleSizeEntries,
                                   const size_t *sampleSizeArray,
                                   CMSampleBufferRef *sampleBufferOut);

OSStatus CMSampleBufferCreateReadyWithImageBuffer(CFAllocatorRef allocator,
                                                  CVImageBufferRef imageBuffer,
                                                  CMVideoFormatDescriptionRef formatDescription,
                                                  const CMSampleTimingInfo *sampleTiming,
                                                  CMSampleBufferRef *sampleBufferOut);

OSStatus CMAudioSampleBufferCreateReadyWithPacketDescriptions(
    CFAllocatorRef allocator,
    CMBlockBufferRef dataBuffer,
    CMFormatDescriptionRef formatDescription,
    CMItemCount numSamples,
    CMTime presentationTimeStamp,
    const AudioStreamPacketDescription *packetDescriptions,
    CMSampleBufferRef *sampleBufferOut);

#if defined(__cplusplus)
}
#endif

#endif /* AT_COREMEDIA_COMPATIBILITY_H */
