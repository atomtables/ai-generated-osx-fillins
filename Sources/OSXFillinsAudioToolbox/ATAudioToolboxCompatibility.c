#include "ATAudioToolboxCompatibility.h"

#include <string.h>

static Float64 ATGetAudioQueuePlayRate(AudioQueueRef inAQ)
{
    AudioQueueParameterValue rate = 1.0f;
    if (inAQ != NULL) {
        OSStatus err = AudioQueueGetParameter(inAQ, kAudioQueueParam_PlayRate, &rate);
        if (err != noErr || rate <= 0.0f) {
            rate = 1.0f;
        }
    }
    return (Float64)rate;
}

OSStatus AudioQueueConvertToScaledSampleTime(AudioQueueRef inAQ,
                                             Float64 inSampleTime,
                                             Float64 *outScaledSampleTime)
{
    if (inAQ == NULL || outScaledSampleTime == NULL) {
        return kAudio_ParamError;
    }
    Float64 rate = ATGetAudioQueuePlayRate(inAQ);
    *outScaledSampleTime = inSampleTime * rate;
    return noErr;
}

OSStatus AudioQueueConvertToUnscaledSampleTime(AudioQueueRef inAQ,
                                               Float64 inScaledSampleTime,
                                               Float64 *outSampleTime)
{
    if (inAQ == NULL || outSampleTime == NULL) {
        return kAudio_ParamError;
    }
    Float64 rate = ATGetAudioQueuePlayRate(inAQ);
    *outSampleTime = inScaledSampleTime / rate;
    return noErr;
}

OSStatus AudioQueueProcessingTapGetQueueTime_CM2(AudioQueueProcessingTapRef inAQTap,
                                                 Float64 *outQueueSampleTime,
                                                 UInt32 *outQueueFrameCount,
                                                 Float64 *outQueueScaledSampleTime,
                                                 UInt32 *outQueueScaledFrameCount,
                                                 void *outTimeStampInfo,
                                                 UInt32 *ioTimeStampInfoSize)
{
    Float64 sampleTime = 0.0;
    UInt32 frameCount = 0;
    OSStatus err = AudioQueueProcessingTapGetQueueTime(inAQTap, &sampleTime, &frameCount);
    if (err != noErr) {
        return err;
    }
    if (outQueueSampleTime != NULL) {
        *outQueueSampleTime = sampleTime;
    }
    if (outQueueFrameCount != NULL) {
        *outQueueFrameCount = frameCount;
    }
    if (outQueueScaledSampleTime != NULL) {
        *outQueueScaledSampleTime = sampleTime;
    }
    if (outQueueScaledFrameCount != NULL) {
        *outQueueScaledFrameCount = frameCount;
    }
    if (outTimeStampInfo != NULL && ioTimeStampInfoSize != NULL) {
        if (*ioTimeStampInfoSize > 0) {
            memset(outTimeStampInfo, 0, *ioTimeStampInfoSize);
        }
        *ioTimeStampInfoSize = 0;
    }
    return noErr;
}
