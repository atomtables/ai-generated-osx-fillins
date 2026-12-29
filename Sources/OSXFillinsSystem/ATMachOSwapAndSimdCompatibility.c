#include "ATMachOSwapAndSimdCompatibility.h"

#include <math.h>
#include <string.h>

#if !defined(LC_SEGMENT_64)
#define LC_SEGMENT_64 0x19
#endif

static uint32_t ATSwap32(uint32_t x)
{
    return ((x & 0x000000ffU) << 24) |
           ((x & 0x0000ff00U) << 8)  |
           ((x & 0x00ff0000U) >> 8)  |
           ((x & 0xff000000U) >> 24);
}

static uint64_t ATSwap64(uint64_t x)
{
    return ((uint64_t)ATSwap32((uint32_t)(x & 0xffffffffULL)) << 32) |
           (uint64_t)ATSwap32((uint32_t)(x >> 32));
}

const struct section_64 *getsectbynamefromheaderwithswap_64(struct mach_header_64 *mhp,
                                                            const char *segname,
                                                            const char *sectname,
                                                            int fSwap)
{
    if (mhp == NULL || segname == NULL || sectname == NULL) {
        return NULL;
    }

    uint32_t ncmds = fSwap ? ATSwap32(mhp->ncmds) : mhp->ncmds;
    struct load_command *lc = (struct load_command *)(mhp + 1);

    for (uint32_t i = 0; i < ncmds; i++) {
        uint32_t cmd = fSwap ? ATSwap32(lc->cmd) : lc->cmd;
        uint32_t cmdsize = fSwap ? ATSwap32(lc->cmdsize) : lc->cmdsize;
        if (cmdsize < sizeof(struct load_command)) {
            return NULL;
        }
        if (cmd == LC_SEGMENT_64) {
            struct segment_command_64 *seg = (struct segment_command_64 *)lc;
            if (strncmp(seg->segname, segname, 16) == 0) {
                uint32_t nsects = fSwap ? ATSwap32(seg->nsects) : seg->nsects;
                struct section_64 *sects = (struct section_64 *)(seg + 1);
                for (uint32_t j = 0; j < nsects; j++) {
                    if (strncmp(sects[j].sectname, sectname, 16) == 0 &&
                        strncmp(sects[j].segname, segname, 16) == 0) {
                        return &sects[j];
                    }
                }
            }
        }
        lc = (struct load_command *)((uint8_t *)lc + cmdsize);
    }
    return NULL;
}

void swap_dyld_info_command(struct dyld_info_command *ed, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (ed == NULL) return;
    ed->cmd            = ATSwap32(ed->cmd);
    ed->cmdsize        = ATSwap32(ed->cmdsize);
    ed->rebase_off     = ATSwap32(ed->rebase_off);
    ed->rebase_size    = ATSwap32(ed->rebase_size);
    ed->bind_off       = ATSwap32(ed->bind_off);
    ed->bind_size      = ATSwap32(ed->bind_size);
    ed->weak_bind_off  = ATSwap32(ed->weak_bind_off);
    ed->weak_bind_size = ATSwap32(ed->weak_bind_size);
    ed->lazy_bind_off  = ATSwap32(ed->lazy_bind_off);
    ed->lazy_bind_size = ATSwap32(ed->lazy_bind_size);
    ed->export_off     = ATSwap32(ed->export_off);
    ed->export_size    = ATSwap32(ed->export_size);
}

void swap_encryption_command(struct encryption_info_command *ec, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (ec == NULL) return;
    ec->cmd       = ATSwap32(ec->cmd);
    ec->cmdsize   = ATSwap32(ec->cmdsize);
    ec->cryptoff  = ATSwap32(ec->cryptoff);
    ec->cryptsize = ATSwap32(ec->cryptsize);
    ec->cryptid   = ATSwap32(ec->cryptid);
}

void swap_encryption_command_64(struct encryption_info_command_64 *ec, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (ec == NULL) return;
    ec->cmd       = ATSwap32(ec->cmd);
    ec->cmdsize   = ATSwap32(ec->cmdsize);
    ec->cryptoff  = ATSwap32(ec->cryptoff);
    ec->cryptsize = ATSwap32(ec->cryptsize);
    ec->cryptid   = ATSwap32(ec->cryptid);
    ec->pad       = ATSwap32(ec->pad);
}

void swap_entry_point_command(struct entry_point_command *ep, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (ep == NULL) return;
    ep->cmd       = ATSwap32(ep->cmd);
    ep->cmdsize   = ATSwap32(ep->cmdsize);
    ep->entryoff  = ATSwap64(ep->entryoff);
    ep->stacksize = ATSwap64(ep->stacksize);
}

void swap_linkedit_data_command(struct linkedit_data_command *ld, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (ld == NULL) return;
    ld->cmd      = ATSwap32(ld->cmd);
    ld->cmdsize  = ATSwap32(ld->cmdsize);
    ld->dataoff  = ATSwap32(ld->dataoff);
    ld->datasize = ATSwap32(ld->datasize);
}

void swap_linker_option_command(struct linker_option_command *lo, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (lo == NULL) return;
    lo->cmd     = ATSwap32(lo->cmd);
    lo->cmdsize = ATSwap32(lo->cmdsize);
    lo->count   = ATSwap32(lo->count);
}

void swap_rpath_command(struct rpath_command *rpath_cmd, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (rpath_cmd == NULL) return;
    rpath_cmd->cmd         = ATSwap32(rpath_cmd->cmd);
    rpath_cmd->cmdsize     = ATSwap32(rpath_cmd->cmdsize);
    rpath_cmd->path.offset = ATSwap32(rpath_cmd->path.offset);
}

void swap_source_version_command(struct source_version_command *sv, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (sv == NULL) return;
    sv->cmd     = ATSwap32(sv->cmd);
    sv->cmdsize = ATSwap32(sv->cmdsize);
    sv->version = ATSwap64(sv->version);
}

void swap_twolevel_hints_command(struct twolevel_hints_command *hints_cmd, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (hints_cmd == NULL) return;
    hints_cmd->cmd     = ATSwap32(hints_cmd->cmd);
    hints_cmd->cmdsize = ATSwap32(hints_cmd->cmdsize);
    hints_cmd->offset  = ATSwap32(hints_cmd->offset);
    hints_cmd->nhints  = ATSwap32(hints_cmd->nhints);
}

void swap_version_min_command(struct version_min_command *ver_cmd, enum NXByteOrder target_byte_sex)
{
    (void)target_byte_sex;
    if (ver_cmd == NULL) return;
    ver_cmd->cmd     = ATSwap32(ver_cmd->cmd);
    ver_cmd->cmdsize = ATSwap32(ver_cmd->cmdsize);
    ver_cmd->version = ATSwap32(ver_cmd->version);
    ver_cmd->sdk     = ATSwap32(ver_cmd->sdk);
}

/* SIMD vector math */
at_float4 __sin_f4(at_float4 x)
{
    return (at_float4){ sinf(x[0]), sinf(x[1]), sinf(x[2]), sinf(x[3]) };
}

at_float4 __cos_f4(at_float4 x)
{
    return (at_float4){ cosf(x[0]), cosf(x[1]), cosf(x[2]), cosf(x[3]) };
}

at_double2 __sin_d2(at_double2 x)
{
    return (at_double2){ sin(x[0]), sin(x[1]) };
}

at_double2 __cos_d2(at_double2 x)
{
    return (at_double2){ cos(x[0]), cos(x[1]) };
}

/* Identity matrices */
const at_matrix_float2x2 matrix_identity_float2x2 = {{
    { 1.0f, 0.0f }, { 0.0f, 1.0f }
}};
const at_matrix_float3x3 matrix_identity_float3x3 = {{
    { 1.0f, 0.0f, 0.0f }, { 0.0f, 1.0f, 0.0f }, { 0.0f, 0.0f, 1.0f }
}};
const at_matrix_float4x4 matrix_identity_float4x4 = {{
    { 1.0f, 0.0f, 0.0f, 0.0f }, { 0.0f, 1.0f, 0.0f, 0.0f },
    { 0.0f, 0.0f, 1.0f, 0.0f }, { 0.0f, 0.0f, 0.0f, 1.0f }
}};
const at_matrix_double2x2 matrix_identity_double2x2 = {{
    { 1.0, 0.0 }, { 0.0, 1.0 }
}};
const at_matrix_double3x3 matrix_identity_double3x3 = {{
    { 1.0, 0.0, 0.0 }, { 0.0, 1.0, 0.0 }, { 0.0, 0.0, 1.0 }
}};
const at_matrix_double4x4 matrix_identity_double4x4 = {{
    { 1.0, 0.0, 0.0, 0.0 }, { 0.0, 1.0, 0.0, 0.0 },
    { 0.0, 0.0, 1.0, 0.0 }, { 0.0, 0.0, 0.0, 1.0 }
}};

/* Generic Gauss-Jordan matrix inversion for double precision (column-major). */
static void ATInvertDoubleMatrix(const double *src, double *dst, int n)
{
    double aug[4][8];
    for (int r = 0; r < n; r++) {
        for (int c = 0; c < n; c++) {
            aug[r][c] = src[c * n + r];
            aug[r][n + c] = (r == c) ? 1.0 : 0.0;
        }
    }

    for (int col = 0; col < n; col++) {
        int pivot = col;
        double maxAbs = fabs(aug[col][col]);
        for (int r = col + 1; r < n; r++) {
            double v = fabs(aug[r][col]);
            if (v > maxAbs) {
                maxAbs = v;
                pivot = r;
            }
        }
        if (maxAbs == 0.0) {
            double nanVal = NAN;
            for (int i = 0; i < n * n; i++) dst[i] = nanVal;
            return;
        }
        if (pivot != col) {
            for (int c = 0; c < 2 * n; c++) {
                double tmp = aug[col][c];
                aug[col][c] = aug[pivot][c];
                aug[pivot][c] = tmp;
            }
        }
        double invDiag = 1.0 / aug[col][col];
        for (int c = 0; c < 2 * n; c++) {
            aug[col][c] *= invDiag;
        }
        for (int r = 0; r < n; r++) {
            if (r == col) continue;
            double factor = aug[r][col];
            for (int c = 0; c < 2 * n; c++) {
                aug[r][c] -= factor * aug[col][c];
            }
        }
    }

    for (int r = 0; r < n; r++) {
        for (int c = 0; c < n; c++) {
            dst[c * n + r] = aug[r][n + c];
        }
    }
}

at_matrix_double2x2 __invert_d2(at_matrix_double2x2 m)
{
    double s[4] = { m.columns[0][0], m.columns[0][1], m.columns[1][0], m.columns[1][1] };
    double d[4];
    ATInvertDoubleMatrix(s, d, 2);
    at_matrix_double2x2 out = {{ { d[0], d[1] }, { d[2], d[3] } }};
    return out;
}

at_matrix_double3x3 __invert_d3(at_matrix_double3x3 m)
{
    double s[9];
    double d[9];
    for (int c = 0; c < 3; c++)
        for (int r = 0; r < 3; r++)
            s[c * 3 + r] = m.columns[c][r];
    ATInvertDoubleMatrix(s, d, 3);
    at_matrix_double3x3 out;
    for (int c = 0; c < 3; c++)
        out.columns[c] = (at_double3){ d[c * 3], d[c * 3 + 1], d[c * 3 + 2] };
    return out;
}

at_matrix_double4x4 __invert_d4(at_matrix_double4x4 m)
{
    double s[16];
    double d[16];
    for (int c = 0; c < 4; c++)
        for (int r = 0; r < 4; r++)
            s[c * 4 + r] = m.columns[c][r];
    ATInvertDoubleMatrix(s, d, 4);
    at_matrix_double4x4 out;
    for (int c = 0; c < 4; c++)
        out.columns[c] = (at_double4){ d[c * 4], d[c * 4 + 1], d[c * 4 + 2], d[c * 4 + 3] };
    return out;
}

at_matrix_float2x2 __invert_f2(at_matrix_float2x2 m)
{
    double s[4] = { m.columns[0][0], m.columns[0][1], m.columns[1][0], m.columns[1][1] };
    double d[4];
    ATInvertDoubleMatrix(s, d, 2);
    at_matrix_float2x2 out = {{ { (float)d[0], (float)d[1] }, { (float)d[2], (float)d[3] } }};
    return out;
}

at_matrix_float3x3 __invert_f3(at_matrix_float3x3 m)
{
    double s[9];
    double d[9];
    for (int c = 0; c < 3; c++)
        for (int r = 0; r < 3; r++)
            s[c * 3 + r] = m.columns[c][r];
    ATInvertDoubleMatrix(s, d, 3);
    at_matrix_float3x3 out;
    for (int c = 0; c < 3; c++)
        out.columns[c] = (at_float3){ (float)d[c * 3], (float)d[c * 3 + 1], (float)d[c * 3 + 2] };
    return out;
}

at_matrix_float4x4 __invert_f4(at_matrix_float4x4 m)
{
    double s[16];
    double d[16];
    for (int c = 0; c < 4; c++)
        for (int r = 0; r < 4; r++)
            s[c * 4 + r] = m.columns[c][r];
    ATInvertDoubleMatrix(s, d, 4);
    at_matrix_float4x4 out;
    for (int c = 0; c < 4; c++)
        out.columns[c] = (at_float4){ (float)d[c * 4], (float)d[c * 4 + 1], (float)d[c * 4 + 2], (float)d[c * 4 + 3] };
    return out;
}
