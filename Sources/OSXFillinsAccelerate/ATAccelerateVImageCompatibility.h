#ifndef AT_ACCELERATE_VIMAGE_COMPATIBILITY_H
#define AT_ACCELERATE_VIMAGE_COMPATIBILITY_H

#include <Accelerate/Accelerate.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

/* OS X 10.10 vImage Y'CbCr <-> ARGB types (guarded if already defined in 10.10+ SDK). */
#if !defined(MAC_OS_X_VERSION_10_10) || (MAC_OS_X_VERSION_MAX_ALLOWED < MAC_OS_X_VERSION_10_10)

typedef enum {
    kvImageARGB8888   = 0,
    kvImageARGB16U    = 1,
    kvImageARGB16Q12  = 2
} vImageARGBType;

typedef enum {
    kvImage422CbYpCrYp8                  = 0,
    kvImage422YpCbYpCr8                  = 1,
    kvImage422CbYpCrYp8_AA8              = 2,
    kvImage420Yp8_Cb8_Cr8                = 3,
    kvImage420Yp8_CbCr8                  = 4,
    kvImage444AYpCbCr8                   = 5,
    kvImage444CrYpCb8                    = 6,
    kvImage444CbYpCrA8                   = 7,
    kvImage444CrYpCb10                   = 8,
    kvImage422CrYpCbYpCbYpCbYpCrYpCrYp10 = 9,
    kvImage422CbYpCrYp16                 = 13,
    kvImage444AYpCbCr16                  = 14
} vImageYpCbCrType;

typedef struct vImage_YpCbCrToARGBMatrix {
    float Yp;
    float Cr_R;
    float Cr_G;
    float Cb_G;
    float Cb_B;
} vImage_YpCbCrToARGBMatrix;

typedef struct vImage_ARGBToYpCbCrMatrix {
    float R_Yp;
    float G_Yp;
    float B_Yp;
    float R_Cb;
    float G_Cb;
    float B_Cb_R_Cr;
    float G_Cr;
    float B_Cr;
} vImage_ARGBToYpCbCrMatrix;

typedef struct vImage_YpCbCrToARGB {
    uint8_t __attribute__((__aligned__(16))) opaque[128];
} vImage_YpCbCrToARGB;

typedef struct vImage_ARGBToYpCbCr {
    uint8_t __attribute__((__aligned__(16))) opaque[128];
} vImage_ARGBToYpCbCr;

typedef struct vImage_YpCbCrPixelRange {
    int32_t Yp_bias;
    int32_t CbCr_bias;
    int32_t YpRangeMax;
    int32_t CbCrRangeMax;
    int32_t YpMax;
    int32_t YpMin;
    int32_t CbCrMax;
    int32_t CbCrMin;
} vImage_YpCbCrPixelRange;

#endif /* < 10.10 SDK */

/* Standard ITU-R matrix pointer constants (ABI: const vImage_*Matrix *). */
extern const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_601_4;
extern const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_709_2;
extern const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4;
extern const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2;

/* Conversion info generators. */
vImage_Error vImageConvert_YpCbCrToARGB_GenerateConversion(
    const vImage_YpCbCrToARGBMatrix *matrix,
    const vImage_YpCbCrPixelRange *pixelRange,
    vImage_YpCbCrToARGB *outInfo,
    vImageYpCbCrType inYpCbCrType,
    vImageARGBType outARGBType,
    vImage_Flags flags);

vImage_Error vImageConvert_ARGBToYpCbCr_GenerateConversion(
    const vImage_ARGBToYpCbCrMatrix *matrix,
    const vImage_YpCbCrPixelRange *pixelRange,
    vImage_ARGBToYpCbCr *outInfo,
    vImageARGBType inARGBType,
    vImageYpCbCrType outYpCbCrType,
    vImage_Flags flags);

/* 4:2:0 planar (y420 / f420) */
vImage_Error vImageConvert_420Yp8_Cb8_Cr8ToARGB8888(
    const vImage_Buffer *srcYp,
    const vImage_Buffer *srcCb,
    const vImage_Buffer *srcCr,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags);

vImage_Error vImageConvert_ARGB8888To420Yp8_Cb8_Cr8(
    const vImage_Buffer *src,
    const vImage_Buffer *destYp,
    const vImage_Buffer *destCb,
    const vImage_Buffer *destCr,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags);

/* 4:2:0 biplanar (420v / 420f / NV12) */
vImage_Error vImageConvert_420Yp8_CbCr8ToARGB8888(
    const vImage_Buffer *srcYp,
    const vImage_Buffer *srcCbCr,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags);

vImage_Error vImageConvert_ARGB8888To420Yp8_CbCr8(
    const vImage_Buffer *src,
    const vImage_Buffer *destYp,
    const vImage_Buffer *destCbCr,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags);

/* 4:2:2 packed UYVY ('2vuy') */
vImage_Error vImageConvert_422CbYpCrYp8ToARGB8888(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags);

vImage_Error vImageConvert_ARGB8888To422CbYpCrYp8(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags);

/* 4:2:2 packed YUY2 ('yuvs' / 'yuvf') */
vImage_Error vImageConvert_422YpCbYpCr8ToARGB8888(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags);

vImage_Error vImageConvert_ARGB8888To422YpCbYpCr8(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags);

/* 4:2:2 10-bit packed ('v210') */
vImage_Error vImageConvert_422CrYpCbYpCbYpCbYpCrYpCrYp10ToARGB8888(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags);

vImage_Error vImageConvert_ARGB8888To422CrYpCbYpCbYpCbYpCrYpCrYp10(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags);

#if defined(__cplusplus)
}
#endif

#endif /* AT_ACCELERATE_VIMAGE_COMPATIBILITY_H */
