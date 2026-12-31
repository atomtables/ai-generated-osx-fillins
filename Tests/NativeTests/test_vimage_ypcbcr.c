#include "ATAccelerateVImageCompatibility.h"

#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int max_channel_diff(const uint8_t *a, const uint8_t *b, size_t count)
{
    int maxd = 0;
    for (size_t i = 0; i < count; i++) {
        int d = abs((int)a[i] - (int)b[i]);
        if (d > maxd) maxd = d;
    }
    return maxd;
}

int main(void)
{
    printf("Running vImage YpCbCr <-> ARGB8888 unit tests...\n");

    const vImagePixelCount W = 12, H = 8;
    uint8_t srcARGB[H * W * 4];
    uint8_t dstARGB[H * W * 4];

    /* Solid neutral grey/color blocks (2x2 friendly so 4:2:0/4:2:2 are lossless up to rounding). */
    for (vImagePixelCount y = 0; y < H; y++) {
        for (vImagePixelCount x = 0; x < W; x++) {
            uint8_t *p = &srcARGB[(y * W + x) * 4];
            p[0] = 255;
            if ((x / 6) == 0 && (y / 4) == 0) { p[1] = 220; p[2] = 60;  p[3] = 40;  }
            else if ((x / 6) == 1 && (y / 4) == 0) { p[1] = 40;  p[2] = 190; p[3] = 70;  }
            else if ((x / 6) == 0 && (y / 4) == 1) { p[1] = 50;  p[2] = 90;  p[3] = 230; }
            else                                   { p[1] = 200; p[2] = 200; p[3] = 200; }
        }
    }

    vImage_YpCbCrPixelRange range8 = { 16, 128, 235, 240, 235, 16, 240, 16 };
    vImage_YpCbCrPixelRange range10 = { 64, 512, 940, 960, 940, 64, 960, 64 };

    vImage_ARGBToYpCbCr r2y;
    vImage_YpCbCrToARGB y2r;
    assert(vImageConvert_ARGBToYpCbCr_GenerateConversion(
        kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2, &range8, &r2y,
        kvImageARGB8888, kvImage420Yp8_CbCr8, kvImageNoFlags) == kvImageNoError);
    assert(vImageConvert_YpCbCrToARGB_GenerateConversion(
        kvImage_YpCbCrToARGBMatrix_ITU_R_709_2, &range8, &y2r,
        kvImage420Yp8_CbCr8, kvImageARGB8888, kvImageNoFlags) == kvImageNoError);

    vImage_Buffer bufSrc = { srcARGB, H, W, W * 4 };
    vImage_Buffer bufDst = { dstARGB, H, W, W * 4 };

    /* 1. 4:2:0 Planar */
    uint8_t yp[H * W], cb[(H / 2) * (W / 2)], cr[(H / 2) * (W / 2)];
    vImage_Buffer bY = { yp, H, W, W }, bCb = { cb, H / 2, W / 2, W / 2 }, bCr = { cr, H / 2, W / 2, W / 2 };
    assert(vImageConvert_ARGB8888To420Yp8_Cb8_Cr8(&bufSrc, &bY, &bCb, &bCr, &r2y, NULL, 0) == kvImageNoError);
    memset(dstARGB, 0, sizeof(dstARGB));
    assert(vImageConvert_420Yp8_Cb8_Cr8ToARGB8888(&bY, &bCb, &bCr, &bufDst, &y2r, NULL, 255, 0) == kvImageNoError);
    int d1 = max_channel_diff(srcARGB, dstARGB, sizeof(srcARGB));
    printf("  [TEST] 420Yp8_Cb8_Cr8 max diff = %d\n", d1);
    assert(d1 <= 3);

    /* 2. 4:2:0 Biplanar NV12 */
    uint8_t cbcr[(H / 2) * W];
    vImage_Buffer bCbCr = { cbcr, H / 2, W / 2, W };
    assert(vImageConvert_ARGB8888To420Yp8_CbCr8(&bufSrc, &bY, &bCbCr, &r2y, NULL, 0) == kvImageNoError);
    memset(dstARGB, 0, sizeof(dstARGB));
    assert(vImageConvert_420Yp8_CbCr8ToARGB8888(&bY, &bCbCr, &bufDst, &y2r, NULL, 255, 0) == kvImageNoError);
    int d2 = max_channel_diff(srcARGB, dstARGB, sizeof(srcARGB));
    printf("  [TEST] 420Yp8_CbCr8 max diff   = %d\n", d2);
    assert(d2 <= 3);

    /* 3. 4:2:2 UYVY (2vuy) */
    uint8_t uyvy[H * W * 2];
    vImage_Buffer bUyvy = { uyvy, H, W, W * 2 };
    assert(vImageConvert_ARGB8888To422CbYpCrYp8(&bufSrc, &bUyvy, &r2y, NULL, 0) == kvImageNoError);
    memset(dstARGB, 0, sizeof(dstARGB));
    assert(vImageConvert_422CbYpCrYp8ToARGB8888(&bUyvy, &bufDst, &y2r, NULL, 255, 0) == kvImageNoError);
    int d3 = max_channel_diff(srcARGB, dstARGB, sizeof(srcARGB));
    printf("  [TEST] 422CbYpCrYp8 max diff   = %d\n", d3);
    assert(d3 <= 3);

    /* 4. 4:2:2 YUY2 (yuvs) */
    uint8_t yuy2[H * W * 2];
    vImage_Buffer bYuy2 = { yuy2, H, W, W * 2 };
    assert(vImageConvert_ARGB8888To422YpCbYpCr8(&bufSrc, &bYuy2, &r2y, NULL, 0) == kvImageNoError);
    memset(dstARGB, 0, sizeof(dstARGB));
    assert(vImageConvert_422YpCbYpCr8ToARGB8888(&bYuy2, &bufDst, &y2r, NULL, 255, 0) == kvImageNoError);
    int d4 = max_channel_diff(srcARGB, dstARGB, sizeof(srcARGB));
    printf("  [TEST] 422YpCbYpCr8 max diff   = %d\n", d4);
    assert(d4 <= 3);

    /* 5. 4:2:2 10-bit packed (v210): W=12 => 2 blocks * 16 bytes = 32 bytes/row */
    vImage_ARGBToYpCbCr r2y10;
    vImage_YpCbCrToARGB y2r10;
    assert(vImageConvert_ARGBToYpCbCr_GenerateConversion(
        kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4, &range10, &r2y10,
        kvImageARGB8888, kvImage422CrYpCbYpCbYpCbYpCrYpCrYp10, kvImageNoFlags) == kvImageNoError);
    assert(vImageConvert_YpCbCrToARGB_GenerateConversion(
        kvImage_YpCbCrToARGBMatrix_ITU_R_601_4, &range10, &y2r10,
        kvImage422CrYpCbYpCbYpCbYpCrYpCrYp10, kvImageARGB8888, kvImageNoFlags) == kvImageNoError);
    uint8_t v210[H * 32];
    vImage_Buffer bV210 = { v210, H, W, 32 };
    assert(vImageConvert_ARGB8888To422CrYpCbYpCbYpCbYpCrYpCrYp10(&bufSrc, &bV210, &r2y10, NULL, 0) == kvImageNoError);
    memset(dstARGB, 0, sizeof(dstARGB));
    assert(vImageConvert_422CrYpCbYpCbYpCbYpCrYpCrYp10ToARGB8888(&bV210, &bufDst, &y2r10, NULL, 255, 0) == kvImageNoError);
    int d5 = max_channel_diff(srcARGB, dstARGB, sizeof(srcARGB));
    printf("  [TEST] v210 10-bit max diff    = %d\n", d5);
    assert(d5 <= 2);

    printf("PASS: 5/5 vImage YpCbCr <-> ARGB8888 round-trip tests succeeded.\n");
    return 0;
}
