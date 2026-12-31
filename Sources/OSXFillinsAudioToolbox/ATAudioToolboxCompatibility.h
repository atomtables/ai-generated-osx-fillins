#ifndef AT_AUDIO_TOOLBOX_COMPATIBILITY_H
#define AT_AUDIO_TOOLBOX_COMPATIBILITY_H

#include <AudioToolbox/AudioToolbox.h>

#if defined(__cplusplus)
extern "C" {
#endif

OSStatus AudioQueueConvertToScaledSampleTime(AudioQueueRef inAQ,
                                             Float64 inSampleTime,
                                             Float64 *outScaledSampleTime);

OSStatus AudioQueueConvertToUnscaledSampleTime(AudioQueueRef inAQ,
                                               Float64 inScaledSampleTime,
                                               Float64 *outSampleTime);

OSStatus AudioQueueProcessingTapGetQueueTime_CM2(AudioQueueProcessingTapRef inAQTap,
                                                 Float64 *outQueueSampleTime,
                                                 UInt32 *outQueueFrameCount,
                                                 Float64 *outQueueScaledSampleTime,
                                                 UInt32 *outQueueScaledFrameCount,
                                                 void *outTimeStampInfo,
                                                 UInt32 *ioTimeStampInfoSize);

#if defined(__cplusplus)
}
#endif

#endif /* AT_AUDIO_TOOLBOX_COMPATIBILITY_H */
