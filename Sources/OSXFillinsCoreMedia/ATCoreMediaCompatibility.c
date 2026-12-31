#include "ATCoreMediaCompatibility.h"

OSStatus CMSampleBufferCreateReady(CFAllocatorRef allocator,
                                   CMBlockBufferRef dataBuffer,
                                   CMFormatDescriptionRef formatDescription,
                                   CMItemCount numSamples,
                                   CMItemCount numSampleTimingEntries,
                                   const CMSampleTimingInfo *sampleTimingArray,
                                   CMItemCount numSampleSizeEntries,
                                   const size_t *sampleSizeArray,
                                   CMSampleBufferRef *sampleBufferOut)
{
    return CMSampleBufferCreate(allocator,
                                dataBuffer,
                                true,
                                NULL,
                                NULL,
                                formatDescription,
                                numSamples,
                                numSampleTimingEntries,
                                sampleTimingArray,
                                numSampleSizeEntries,
                                sampleSizeArray,
                                sampleBufferOut);
}

OSStatus CMSampleBufferCreateReadyWithImageBuffer(CFAllocatorRef allocator,
                                                  CVImageBufferRef imageBuffer,
                                                  CMVideoFormatDescriptionRef formatDescription,
                                                  const CMSampleTimingInfo *sampleTiming,
                                                  CMSampleBufferRef *sampleBufferOut)
{
    return CMSampleBufferCreateForImageBuffer(allocator,
                                              imageBuffer,
                                              true,
                                              NULL,
                                              NULL,
                                              formatDescription,
                                              sampleTiming,
                                              sampleBufferOut);
}

OSStatus CMAudioSampleBufferCreateReadyWithPacketDescriptions(
    CFAllocatorRef allocator,
    CMBlockBufferRef dataBuffer,
    CMFormatDescriptionRef formatDescription,
    CMItemCount numSamples,
    CMTime presentationTimeStamp,
    const AudioStreamPacketDescription *packetDescriptions,
    CMSampleBufferRef *sampleBufferOut)
{
    return CMAudioSampleBufferCreateWithPacketDescriptions(allocator,
                                                           dataBuffer,
                                                           true,
                                                           NULL,
                                                           NULL,
                                                           formatDescription,
                                                           numSamples,
                                                           presentationTimeStamp,
                                                           packetDescriptions,
                                                           sampleBufferOut);
}
