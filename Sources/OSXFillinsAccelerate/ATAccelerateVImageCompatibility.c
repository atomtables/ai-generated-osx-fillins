#include "ATAccelerateVImageCompatibility.h"

#include <math.h>
#include <string.h>

/* ========================================================================= */
/* Standard ITU-R matrix constants (pointers per OS X 10.10 vImage ABI)      */
/* ========================================================================= */

static const vImage_YpCbCrToARGBMatrix kATYpCbCrToARGB_BT601_4 = {
    1.0f, 1.402f, -0.714136286f, -0.344136286f, 1.772f
};

static const vImage_YpCbCrToARGBMatrix kATYpCbCrToARGB_BT709_2 = {
    1.0f, 1.5748f, -0.468124273f, -0.187324273f, 1.8556f
};

static const vImage_ARGBToYpCbCrMatrix kATARGBToYpCbCr_BT601_4 = {
    0.299f, 0.587f, 0.114f,
    -0.168735892f, -0.331264108f, 0.5f,
    -0.418687589f, -0.081312411f
};

static const vImage_ARGBToYpCbCrMatrix kATARGBToYpCbCr_BT709_2 = {
    0.2126f, 0.7152f, 0.0722f,
    -0.114572106f, -0.385427894f, 0.5f,
    -0.454152908f, -0.045847092f
};

const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_601_4 = &kATYpCbCrToARGB_BT601_4;
const vImage_YpCbCrToARGBMatrix *kvImage_YpCbCrToARGBMatrix_ITU_R_709_2 = &kATYpCbCrToARGB_BT709_2;
const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4 = &kATARGBToYpCbCr_BT601_4;
const vImage_ARGBToYpCbCrMatrix *kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2 = &kATARGBToYpCbCr_BT709_2;

/* ========================================================================= */
/* Internal representations stored inside 128-byte opaque vImage structs     */
/* ========================================================================= */

#define AT_VIMAGE_YUV2RGB_MAGIC 0x59555632u /* 'YUV2' */
#define AT_VIMAGE_RGB2YUV_MAGIC 0x52474232u /* 'RGB2' */

typedef struct {
    uint32_t magic;
    uint32_t inType;
    uint32_t outType;
    uint32_t reserved;
    vImage_YpCbCrToARGBMatrix matrix;
    vImage_YpCbCrPixelRange range;
    float yScale;
    float cbCrScale;
} ATYUVToRGBInfo;

typedef struct {
    uint32_t magic;
    uint32_t inType;
    uint32_t outType;
    uint32_t reserved;
    vImage_ARGBToYpCbCrMatrix matrix;
    vImage_YpCbCrPixelRange range;
    float yScale;
    float cbCrScale;
} ATRGBToYUVInfo;

typedef char ATCheckYUV2RGBSize[(sizeof(ATYUVToRGBInfo) <= sizeof(vImage_YpCbCrToARGB)) ? 1 : -1];
typedef char ATCheckRGB2YUVSize[(sizeof(ATRGBToYUVInfo) <= sizeof(vImage_ARGBToYpCbCr)) ? 1 : -1];

static inline int32_t ATClampInt(int32_t v, int32_t lo, int32_t hi)
{
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
}

static inline uint8_t ATClampU8(float v)
{
    int32_t iv = (int32_t)lrintf(v);
    if (iv < 0) return 0;
    if (iv > 255) return 255;
    return (uint8_t)iv;
}

static inline void ATLoadPermute(const uint8_t permuteMap[4], uint8_t outMap[4])
{
    if (permuteMap != NULL) {
        outMap[0] = (uint8_t)(permuteMap[0] & 3);
        outMap[1] = (uint8_t)(permuteMap[1] & 3);
        outMap[2] = (uint8_t)(permuteMap[2] & 3);
        outMap[3] = (uint8_t)(permuteMap[3] & 3);
    } else {
        outMap[0] = 0;
        outMap[1] = 1;
        outMap[2] = 2;
        outMap[3] = 3;
    }
}

static inline void ATYUVPixelToARGB(const ATYUVToRGBInfo *st,
                                    int32_t ypRaw,
                                    int32_t cbRaw,
                                    int32_t crRaw,
                                    uint8_t alpha,
                                    const uint8_t map[4],
                                    uint8_t *dstPx)
{
    int32_t ypC = ATClampInt(ypRaw, st->range.YpMin, st->range.YpMax);
    int32_t cbC = ATClampInt(cbRaw, st->range.CbCrMin, st->range.CbCrMax);
    int32_t crC = ATClampInt(crRaw, st->range.CbCrMin, st->range.CbCrMax);

    float y  = (float)(ypC - st->range.Yp_bias) * st->yScale;
    float cb = (float)(cbC - st->range.CbCr_bias) * st->cbCrScale;
    float cr = (float)(crC - st->range.CbCr_bias) * st->cbCrScale;

    float r = st->matrix.Yp * y + st->matrix.Cr_R * cr;
    float g = st->matrix.Yp * y + st->matrix.Cb_G * cb + st->matrix.Cr_G * cr;
    float b = st->matrix.Yp * y + st->matrix.Cb_B * cb;

    uint8_t argb[4];
    argb[0] = alpha;
    argb[1] = ATClampU8(r * 255.0f);
    argb[2] = ATClampU8(g * 255.0f);
    argb[3] = ATClampU8(b * 255.0f);

    /* permuteMap[i] selects which ARGB channel lands at destination byte i. */
    dstPx[0] = argb[map[0]];
    dstPx[1] = argb[map[1]];
    dstPx[2] = argb[map[2]];
    dstPx[3] = argb[map[3]];
}

static inline void ATARGBPixelToRGBFloat(const uint8_t *srcPx,
                                         const uint8_t map[4],
                                         float *outR,
                                         float *outG,
                                         float *outB)
{
    /* In ARGB->YUV, permuteMap maps input bytes into canonical ARGB channels. */
    uint8_t argb[4];
    argb[0] = srcPx[map[0]];
    argb[1] = srcPx[map[1]];
    argb[2] = srcPx[map[2]];
    argb[3] = srcPx[map[3]];

    *outR = (float)argb[1] / 255.0f;
    *outG = (float)argb[2] / 255.0f;
    *outB = (float)argb[3] / 255.0f;
}

static inline int32_t ATRGBToYp(const ATRGBToYUVInfo *st, float r, float g, float b)
{
    float y = st->matrix.R_Yp * r + st->matrix.G_Yp * g + st->matrix.B_Yp * b;
    int32_t val = (int32_t)lrintf(y * st->yScale) + st->range.Yp_bias;
    return ATClampInt(val, st->range.YpMin, st->range.YpMax);
}

static inline void ATRGBToCbCr(const ATRGBToYUVInfo *st,
                               float r, float g, float b,
                               int32_t *outCb, int32_t *outCr)
{
    float cb = st->matrix.R_Cb * r + st->matrix.G_Cb * g + st->matrix.B_Cb_R_Cr * b;
    float cr = st->matrix.B_Cb_R_Cr * r + st->matrix.G_Cr * g + st->matrix.B_Cr * b;
    *outCb = ATClampInt((int32_t)lrintf(cb * st->cbCrScale) + st->range.CbCr_bias,
                        st->range.CbCrMin, st->range.CbCrMax);
    *outCr = ATClampInt((int32_t)lrintf(cr * st->cbCrScale) + st->range.CbCr_bias,
                        st->range.CbCrMin, st->range.CbCrMax);
}

/* ========================================================================= */
/* Conversion info generators                                                */
/* ========================================================================= */

vImage_Error vImageConvert_YpCbCrToARGB_GenerateConversion(
    const vImage_YpCbCrToARGBMatrix *matrix,
    const vImage_YpCbCrPixelRange *pixelRange,
    vImage_YpCbCrToARGB *outInfo,
    vImageYpCbCrType inYpCbCrType,
    vImageARGBType outARGBType,
    vImage_Flags flags)
{
    (void)flags;
    if (matrix == NULL || pixelRange == NULL || outInfo == NULL) {
        return kvImageNullPointerArgument;
    }
    int32_t ySpan = pixelRange->YpRangeMax - pixelRange->Yp_bias;
    int32_t cSpan = (pixelRange->CbCrRangeMax - pixelRange->CbCr_bias) * 2;
    if (ySpan == 0 || cSpan == 0) {
        return kvImageInvalidParameter;
    }
    memset(outInfo, 0, sizeof(*outInfo));
    ATYUVToRGBInfo *st = (ATYUVToRGBInfo *)outInfo->opaque;
    st->magic = AT_VIMAGE_YUV2RGB_MAGIC;
    st->inType = (uint32_t)inYpCbCrType;
    st->outType = (uint32_t)outARGBType;
    st->matrix = *matrix;
    st->range = *pixelRange;
    st->yScale = 1.0f / (float)ySpan;
    st->cbCrScale = 1.0f / (float)cSpan;
    return kvImageNoError;
}

vImage_Error vImageConvert_ARGBToYpCbCr_GenerateConversion(
    const vImage_ARGBToYpCbCrMatrix *matrix,
    const vImage_YpCbCrPixelRange *pixelRange,
    vImage_ARGBToYpCbCr *outInfo,
    vImageARGBType inARGBType,
    vImageYpCbCrType outYpCbCrType,
    vImage_Flags flags)
{
    (void)flags;
    if (matrix == NULL || pixelRange == NULL || outInfo == NULL) {
        return kvImageNullPointerArgument;
    }
    int32_t ySpan = pixelRange->YpRangeMax - pixelRange->Yp_bias;
    int32_t cSpan = (pixelRange->CbCrRangeMax - pixelRange->CbCr_bias) * 2;
    if (ySpan == 0 || cSpan == 0) {
        return kvImageInvalidParameter;
    }
    memset(outInfo, 0, sizeof(*outInfo));
    ATRGBToYUVInfo *st = (ATRGBToYUVInfo *)outInfo->opaque;
    st->magic = AT_VIMAGE_RGB2YUV_MAGIC;
    st->inType = (uint32_t)inARGBType;
    st->outType = (uint32_t)outYpCbCrType;
    st->matrix = *matrix;
    st->range = *pixelRange;
    st->yScale = (float)ySpan;
    st->cbCrScale = (float)cSpan;
    return kvImageNoError;
}

/* ========================================================================= */
/* 4:2:0 Planar ('y420' / 'f420')                                            */
/* ========================================================================= */

vImage_Error vImageConvert_420Yp8_Cb8_Cr8ToARGB8888(
    const vImage_Buffer *srcYp,
    const vImage_Buffer *srcCb,
    const vImage_Buffer *srcCr,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags)
{
    (void)flags;
    if (!srcYp || !srcCb || !srcCr || !dest || !info) {
        return kvImageNullPointerArgument;
    }
    const ATYUVToRGBInfo *st = (const ATYUVToRGBInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_YUV2RGB_MAGIC) {
        return kvImageInvalidParameter;
    }
    if (!srcYp->data || !srcCb->data || !srcCr->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    if (srcYp->width < w || srcYp->height < h) {
        return kvImageRoiLargerThanInputBuffer;
    }
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *yRow  = (const uint8_t *)srcYp->data + y * srcYp->rowBytes;
        vImagePixelCount cy = y >> 1;
        if (cy >= srcCb->height) cy = srcCb->height - 1;
        const uint8_t *cbRow = (const uint8_t *)srcCb->data + cy * srcCb->rowBytes;
        const uint8_t *crRow = (const uint8_t *)srcCr->data + cy * srcCr->rowBytes;
        uint8_t *dRow = (uint8_t *)dest->data + y * dest->rowBytes;
        for (vImagePixelCount x = 0; x < w; x++) {
            vImagePixelCount cx = x >> 1;
            if (cx >= srcCb->width) cx = srcCb->width - 1;
            ATYUVPixelToARGB(st, yRow[x], cbRow[cx], crRow[cx], alpha, map, dRow + x * 4);
        }
    }
    return kvImageNoError;
}

vImage_Error vImageConvert_ARGB8888To420Yp8_Cb8_Cr8(
    const vImage_Buffer *src,
    const vImage_Buffer *destYp,
    const vImage_Buffer *destCb,
    const vImage_Buffer *destCr,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !destYp || !destCb || !destCr || !info) {
        return kvImageNullPointerArgument;
    }
    const ATRGBToYUVInfo *st = (const ATRGBToYUVInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_RGB2YUV_MAGIC) {
        return kvImageInvalidParameter;
    }
    if (!src->data || !destYp->data || !destCb->data || !destCr->data) {
        return kvImageNullPointerArgument;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = destYp->width;
    vImagePixelCount h = destYp->height;
    if (src->width < w || src->height < h) {
        return kvImageRoiLargerThanInputBuffer;
    }
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *sRow = (const uint8_t *)src->data + y * src->rowBytes;
        uint8_t *yRow = (uint8_t *)destYp->data + y * destYp->rowBytes;
        for (vImagePixelCount x = 0; x < w; x++) {
            float r, g, b;
            ATARGBPixelToRGBFloat(sRow + x * 4, map, &r, &g, &b);
            yRow[x] = (uint8_t)ATClampInt(ATRGBToYp(st, r, g, b), 0, 255);
        }
    }
    vImagePixelCount cw = (w + 1) >> 1;
    vImagePixelCount ch = (h + 1) >> 1;
    if (cw > destCb->width) cw = destCb->width;
    if (ch > destCb->height) ch = destCb->height;
    for (vImagePixelCount cy = 0; cy < ch; cy++) {
        vImagePixelCount y0 = cy * 2;
        vImagePixelCount y1 = (y0 + 1 < h) ? y0 + 1 : y0;
        const uint8_t *s0 = (const uint8_t *)src->data + y0 * src->rowBytes;
        const uint8_t *s1 = (const uint8_t *)src->data + y1 * src->rowBytes;
        uint8_t *cbRow = (uint8_t *)destCb->data + cy * destCb->rowBytes;
        uint8_t *crRow = (uint8_t *)destCr->data + cy * destCr->rowBytes;
        for (vImagePixelCount cx = 0; cx < cw; cx++) {
            vImagePixelCount x0 = cx * 2;
            vImagePixelCount x1 = (x0 + 1 < w) ? x0 + 1 : x0;
            float r0, g0, b0, r1, g1, b1, r2, g2, b2, r3, g3, b3;
            ATARGBPixelToRGBFloat(s0 + x0 * 4, map, &r0, &g0, &b0);
            ATARGBPixelToRGBFloat(s0 + x1 * 4, map, &r1, &g1, &b1);
            ATARGBPixelToRGBFloat(s1 + x0 * 4, map, &r2, &g2, &b2);
            ATARGBPixelToRGBFloat(s1 + x1 * 4, map, &r3, &g3, &b3);
            int32_t cb, cr;
            ATRGBToCbCr(st,
                        0.25f * (r0 + r1 + r2 + r3),
                        0.25f * (g0 + g1 + g2 + g3),
                        0.25f * (b0 + b1 + b2 + b3),
                        &cb, &cr);
            cbRow[cx] = (uint8_t)ATClampInt(cb, 0, 255);
            crRow[cx] = (uint8_t)ATClampInt(cr, 0, 255);
        }
    }
    return kvImageNoError;
}

/* ========================================================================= */
/* 4:2:0 Biplanar NV12 ('420v' / '420f')                                     */
/* ========================================================================= */

vImage_Error vImageConvert_420Yp8_CbCr8ToARGB8888(
    const vImage_Buffer *srcYp,
    const vImage_Buffer *srcCbCr,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags)
{
    (void)flags;
    if (!srcYp || !srcCbCr || !dest || !info) {
        return kvImageNullPointerArgument;
    }
    const ATYUVToRGBInfo *st = (const ATYUVToRGBInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_YUV2RGB_MAGIC) {
        return kvImageInvalidParameter;
    }
    if (!srcYp->data || !srcCbCr->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    if (srcYp->width < w || srcYp->height < h) {
        return kvImageRoiLargerThanInputBuffer;
    }
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *yRow = (const uint8_t *)srcYp->data + y * srcYp->rowBytes;
        vImagePixelCount cy = y >> 1;
        if (cy >= srcCbCr->height) cy = srcCbCr->height - 1;
        const uint8_t *cRow = (const uint8_t *)srcCbCr->data + cy * srcCbCr->rowBytes;
        uint8_t *dRow = (uint8_t *)dest->data + y * dest->rowBytes;
        for (vImagePixelCount x = 0; x < w; x++) {
            vImagePixelCount cx = x >> 1;
            if (cx >= srcCbCr->width) cx = srcCbCr->width - 1;
            ATYUVPixelToARGB(st, yRow[x], cRow[cx * 2], cRow[cx * 2 + 1], alpha, map, dRow + x * 4);
        }
    }
    return kvImageNoError;
}

vImage_Error vImageConvert_ARGB8888To420Yp8_CbCr8(
    const vImage_Buffer *src,
    const vImage_Buffer *destYp,
    const vImage_Buffer *destCbCr,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !destYp || !destCbCr || !info) {
        return kvImageNullPointerArgument;
    }
    const ATRGBToYUVInfo *st = (const ATRGBToYUVInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_RGB2YUV_MAGIC) {
        return kvImageInvalidParameter;
    }
    if (!src->data || !destYp->data || !destCbCr->data) {
        return kvImageNullPointerArgument;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = destYp->width;
    vImagePixelCount h = destYp->height;
    if (src->width < w || src->height < h) {
        return kvImageRoiLargerThanInputBuffer;
    }
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *sRow = (const uint8_t *)src->data + y * src->rowBytes;
        uint8_t *yRow = (uint8_t *)destYp->data + y * destYp->rowBytes;
        for (vImagePixelCount x = 0; x < w; x++) {
            float r, g, b;
            ATARGBPixelToRGBFloat(sRow + x * 4, map, &r, &g, &b);
            yRow[x] = (uint8_t)ATClampInt(ATRGBToYp(st, r, g, b), 0, 255);
        }
    }
    vImagePixelCount cw = (w + 1) >> 1;
    vImagePixelCount ch = (h + 1) >> 1;
    if (cw > destCbCr->width) cw = destCbCr->width;
    if (ch > destCbCr->height) ch = destCbCr->height;
    for (vImagePixelCount cy = 0; cy < ch; cy++) {
        vImagePixelCount y0 = cy * 2;
        vImagePixelCount y1 = (y0 + 1 < h) ? y0 + 1 : y0;
        const uint8_t *s0 = (const uint8_t *)src->data + y0 * src->rowBytes;
        const uint8_t *s1 = (const uint8_t *)src->data + y1 * src->rowBytes;
        uint8_t *cRow = (uint8_t *)destCbCr->data + cy * destCbCr->rowBytes;
        for (vImagePixelCount cx = 0; cx < cw; cx++) {
            vImagePixelCount x0 = cx * 2;
            vImagePixelCount x1 = (x0 + 1 < w) ? x0 + 1 : x0;
            float r0, g0, b0, r1, g1, b1, r2, g2, b2, r3, g3, b3;
            ATARGBPixelToRGBFloat(s0 + x0 * 4, map, &r0, &g0, &b0);
            ATARGBPixelToRGBFloat(s0 + x1 * 4, map, &r1, &g1, &b1);
            ATARGBPixelToRGBFloat(s1 + x0 * 4, map, &r2, &g2, &b2);
            ATARGBPixelToRGBFloat(s1 + x1 * 4, map, &r3, &g3, &b3);
            int32_t cb, cr;
            ATRGBToCbCr(st,
                        0.25f * (r0 + r1 + r2 + r3),
                        0.25f * (g0 + g1 + g2 + g3),
                        0.25f * (b0 + b1 + b2 + b3),
                        &cb, &cr);
            cRow[cx * 2]     = (uint8_t)ATClampInt(cb, 0, 255);
            cRow[cx * 2 + 1] = (uint8_t)ATClampInt(cr, 0, 255);
        }
    }
    return kvImageNoError;
}

/* ========================================================================= */
/* 4:2:2 Packed UYVY ('2vuy')                                                */
/* ========================================================================= */

vImage_Error vImageConvert_422CbYpCrYp8ToARGB8888(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !dest || !info || !src->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    const ATYUVToRGBInfo *st = (const ATYUVToRGBInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_YUV2RGB_MAGIC) {
        return kvImageInvalidParameter;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *sRow = (const uint8_t *)src->data + y * src->rowBytes;
        uint8_t *dRow = (uint8_t *)dest->data + y * dest->rowBytes;
        for (vImagePixelCount x = 0; x < w; x += 2) {
            const uint8_t *p = sRow + (x >> 1) * 4;
            uint8_t cb = p[0], y0 = p[1], cr = p[2], y1 = p[3];
            ATYUVPixelToARGB(st, y0, cb, cr, alpha, map, dRow + x * 4);
            if (x + 1 < w) {
                ATYUVPixelToARGB(st, y1, cb, cr, alpha, map, dRow + (x + 1) * 4);
            }
        }
    }
    return kvImageNoError;
}

vImage_Error vImageConvert_ARGB8888To422CbYpCrYp8(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !dest || !info || !src->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    const ATRGBToYUVInfo *st = (const ATRGBToYUVInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_RGB2YUV_MAGIC) {
        return kvImageInvalidParameter;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *sRow = (const uint8_t *)src->data + y * src->rowBytes;
        uint8_t *dRow = (uint8_t *)dest->data + y * dest->rowBytes;
        for (vImagePixelCount x = 0; x < w; x += 2) {
            float r0, g0, b0, r1, g1, b1;
            ATARGBPixelToRGBFloat(sRow + x * 4, map, &r0, &g0, &b0);
            if (x + 1 < w) {
                ATARGBPixelToRGBFloat(sRow + (x + 1) * 4, map, &r1, &g1, &b1);
            } else {
                r1 = r0; g1 = g0; b1 = b0;
            }
            int32_t y0 = ATRGBToYp(st, r0, g0, b0);
            int32_t y1 = ATRGBToYp(st, r1, g1, b1);
            int32_t cb, cr;
            ATRGBToCbCr(st, 0.5f * (r0 + r1), 0.5f * (g0 + g1), 0.5f * (b0 + b1), &cb, &cr);
            uint8_t *p = dRow + (x >> 1) * 4;
            p[0] = (uint8_t)ATClampInt(cb, 0, 255);
            p[1] = (uint8_t)ATClampInt(y0, 0, 255);
            p[2] = (uint8_t)ATClampInt(cr, 0, 255);
            p[3] = (uint8_t)ATClampInt(y1, 0, 255);
        }
    }
    return kvImageNoError;
}

/* ========================================================================= */
/* 4:2:2 Packed YUY2 ('yuvs' / 'yuvf')                                       */
/* ========================================================================= */

vImage_Error vImageConvert_422YpCbYpCr8ToARGB8888(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !dest || !info || !src->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    const ATYUVToRGBInfo *st = (const ATYUVToRGBInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_YUV2RGB_MAGIC) {
        return kvImageInvalidParameter;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *sRow = (const uint8_t *)src->data + y * src->rowBytes;
        uint8_t *dRow = (uint8_t *)dest->data + y * dest->rowBytes;
        for (vImagePixelCount x = 0; x < w; x += 2) {
            const uint8_t *p = sRow + (x >> 1) * 4;
            uint8_t y0 = p[0], cb = p[1], y1 = p[2], cr = p[3];
            ATYUVPixelToARGB(st, y0, cb, cr, alpha, map, dRow + x * 4);
            if (x + 1 < w) {
                ATYUVPixelToARGB(st, y1, cb, cr, alpha, map, dRow + (x + 1) * 4);
            }
        }
    }
    return kvImageNoError;
}

vImage_Error vImageConvert_ARGB8888To422YpCbYpCr8(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !dest || !info || !src->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    const ATRGBToYUVInfo *st = (const ATRGBToYUVInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_RGB2YUV_MAGIC) {
        return kvImageInvalidParameter;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *sRow = (const uint8_t *)src->data + y * src->rowBytes;
        uint8_t *dRow = (uint8_t *)dest->data + y * dest->rowBytes;
        for (vImagePixelCount x = 0; x < w; x += 2) {
            float r0, g0, b0, r1, g1, b1;
            ATARGBPixelToRGBFloat(sRow + x * 4, map, &r0, &g0, &b0);
            if (x + 1 < w) {
                ATARGBPixelToRGBFloat(sRow + (x + 1) * 4, map, &r1, &g1, &b1);
            } else {
                r1 = r0; g1 = g0; b1 = b0;
            }
            int32_t y0 = ATRGBToYp(st, r0, g0, b0);
            int32_t y1 = ATRGBToYp(st, r1, g1, b1);
            int32_t cb, cr;
            ATRGBToCbCr(st, 0.5f * (r0 + r1), 0.5f * (g0 + g1), 0.5f * (b0 + b1), &cb, &cr);
            uint8_t *p = dRow + (x >> 1) * 4;
            p[0] = (uint8_t)ATClampInt(y0, 0, 255);
            p[1] = (uint8_t)ATClampInt(cb, 0, 255);
            p[2] = (uint8_t)ATClampInt(y1, 0, 255);
            p[3] = (uint8_t)ATClampInt(cr, 0, 255);
        }
    }
    return kvImageNoError;
}

/* ========================================================================= */
/* 4:2:2 10-bit Packed ('v210'): 4 uint32 words = 6 pixels                   */
/*   word0: [Cr0:29..20][Y0:19..10][Cb0:9..0]                                */
/*   word1: [Y2:29..20][Cb1:19..10][Y1:9..0]                                 */
/*   word2: [Cb2:29..20][Y3:19..10][Cr1:9..0]                                */
/*   word3: [Y5:29..20][Cr2:19..10][Y4:9..0]                                 */
/* ========================================================================= */

vImage_Error vImageConvert_422CrYpCbYpCbYpCbYpCrYpCrYp10ToARGB8888(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_YpCbCrToARGB *info,
    const uint8_t permuteMap[4],
    const uint8_t alpha,
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !dest || !info || !src->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    const ATYUVToRGBInfo *st = (const ATYUVToRGBInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_YUV2RGB_MAGIC) {
        return kvImageInvalidParameter;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint32_t *wRow = (const uint32_t *)((const uint8_t *)src->data + y * src->rowBytes);
        uint8_t *dRow = (uint8_t *)dest->data + y * dest->rowBytes;
        for (vImagePixelCount x = 0; x < w; x += 6) {
            uint32_t w0 = wRow[0], w1 = wRow[1], w2 = wRow[2], w3 = wRow[3];
            wRow += 4;
            int32_t cb0 = (int32_t)(w0 & 0x3FFu);
            int32_t y0  = (int32_t)((w0 >> 10) & 0x3FFu);
            int32_t cr0 = (int32_t)((w0 >> 20) & 0x3FFu);

            int32_t y1  = (int32_t)(w1 & 0x3FFu);
            int32_t cb1 = (int32_t)((w1 >> 10) & 0x3FFu);
            int32_t y2  = (int32_t)((w1 >> 20) & 0x3FFu);

            int32_t cr1 = (int32_t)(w2 & 0x3FFu);
            int32_t y3  = (int32_t)((w2 >> 10) & 0x3FFu);
            int32_t cb2 = (int32_t)((w2 >> 20) & 0x3FFu);

            int32_t y4  = (int32_t)(w3 & 0x3FFu);
            int32_t cr2 = (int32_t)((w3 >> 10) & 0x3FFu);
            int32_t y5  = (int32_t)((w3 >> 20) & 0x3FFu);

            int32_t ys[6]  = { y0, y1, y2, y3, y4, y5 };
            int32_t cbs[6] = { cb0, cb0, cb1, cb1, cb2, cb2 };
            int32_t crs[6] = { cr0, cr0, cr1, cr1, cr2, cr2 };
            for (vImagePixelCount k = 0; k < 6 && (x + k) < w; k++) {
                ATYUVPixelToARGB(st, ys[k], cbs[k], crs[k], alpha, map, dRow + (x + k) * 4);
            }
        }
    }
    return kvImageNoError;
}

vImage_Error vImageConvert_ARGB8888To422CrYpCbYpCbYpCbYpCrYpCrYp10(
    const vImage_Buffer *src,
    const vImage_Buffer *dest,
    const vImage_ARGBToYpCbCr *info,
    const uint8_t permuteMap[4],
    vImage_Flags flags)
{
    (void)flags;
    if (!src || !dest || !info || !src->data || !dest->data) {
        return kvImageNullPointerArgument;
    }
    const ATRGBToYUVInfo *st = (const ATRGBToYUVInfo *)info->opaque;
    if (st->magic != AT_VIMAGE_RGB2YUV_MAGIC) {
        return kvImageInvalidParameter;
    }
    uint8_t map[4];
    ATLoadPermute(permuteMap, map);

    vImagePixelCount w = dest->width;
    vImagePixelCount h = dest->height;
    for (vImagePixelCount y = 0; y < h; y++) {
        const uint8_t *sRow = (const uint8_t *)src->data + y * src->rowBytes;
        uint32_t *wRow = (uint32_t *)((uint8_t *)dest->data + y * dest->rowBytes);
        for (vImagePixelCount x = 0; x < w; x += 6) {
            float r[6], g[6], b[6];
            int32_t yv[6];
            for (vImagePixelCount k = 0; k < 6; k++) {
                vImagePixelCount px = (x + k < w) ? (x + k) : (w - 1);
                ATARGBPixelToRGBFloat(sRow + px * 4, map, &r[k], &g[k], &b[k]);
                yv[k] = ATClampInt(ATRGBToYp(st, r[k], g[k], b[k]), 0, 1023);
            }
            int32_t cb[3], cr[3];
            for (int pair = 0; pair < 3; pair++) {
                int i0 = pair * 2;
                int i1 = i0 + 1;
                ATRGBToCbCr(st,
                            0.5f * (r[i0] + r[i1]),
                            0.5f * (g[i0] + g[i1]),
                            0.5f * (b[i0] + b[i1]),
                            &cb[pair], &cr[pair]);
                cb[pair] = ATClampInt(cb[pair], 0, 1023);
                cr[pair] = ATClampInt(cr[pair], 0, 1023);
            }
            wRow[0] = ((uint32_t)cr[0] << 20) | ((uint32_t)yv[0] << 10) | (uint32_t)cb[0];
            wRow[1] = ((uint32_t)yv[2] << 20) | ((uint32_t)cb[1] << 10) | (uint32_t)yv[1];
            wRow[2] = ((uint32_t)cb[2] << 20) | ((uint32_t)yv[3] << 10) | (uint32_t)cr[1];
            wRow[3] = ((uint32_t)yv[5] << 20) | ((uint32_t)cr[2] << 10) | (uint32_t)yv[4];
            wRow += 4;
        }
    }
    return kvImageNoError;
}
