#ifndef AT_MACHO_SWAP_AND_SIMD_COMPATIBILITY_H
#define AT_MACHO_SWAP_AND_SIMD_COMPATIBILITY_H

#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

#if defined(__APPLE__)
#include <mach-o/getsect.h>
#include <mach-o/loader.h>
#include <mach-o/swap.h>
#else
/* Portable minimal Mach-O definitions for native Linux testing. */
enum NXByteOrder {
    NX_UnknownByteOrder = 0,
    NX_LittleEndian     = 1,
    NX_BigEndian        = 2
};

struct mach_header_64 {
    uint32_t magic;
    int32_t cputype;
    int32_t cpusubtype;
    uint32_t filetype;
    uint32_t ncmds;
    uint32_t sizeofcmds;
    uint32_t flags;
    uint32_t reserved;
};

struct load_command {
    uint32_t cmd;
    uint32_t cmdsize;
};

struct segment_command_64 {
    uint32_t cmd;
    uint32_t cmdsize;
    char segname[16];
    uint64_t vmaddr;
    uint64_t vmsize;
    uint64_t fileoff;
    uint64_t filesize;
    int32_t maxprot;
    int32_t initprot;
    uint32_t nsects;
    uint32_t flags;
};

struct section_64 {
    char sectname[16];
    char segname[16];
    uint64_t addr;
    uint64_t size;
    uint32_t offset;
    uint32_t align;
    uint32_t reloff;
    uint32_t nreloc;
    uint32_t flags;
    uint32_t reserved1;
    uint32_t reserved2;
    uint32_t reserved3;
};

struct dyld_info_command {
    uint32_t cmd, cmdsize;
    uint32_t rebase_off, rebase_size;
    uint32_t bind_off, bind_size;
    uint32_t weak_bind_off, weak_bind_size;
    uint32_t lazy_bind_off, lazy_bind_size;
    uint32_t export_off, export_size;
};

struct encryption_info_command {
    uint32_t cmd, cmdsize, cryptoff, cryptsize, cryptid;
};

struct encryption_info_command_64 {
    uint32_t cmd, cmdsize, cryptoff, cryptsize, cryptid, pad;
};

struct entry_point_command {
    uint32_t cmd, cmdsize;
    uint64_t entryoff;
    uint64_t stacksize;
};

struct linkedit_data_command {
    uint32_t cmd, cmdsize, dataoff, datasize;
};

struct linker_option_command {
    uint32_t cmd, cmdsize, count;
};

struct lc_str {
    uint32_t offset;
};

struct rpath_command {
    uint32_t cmd, cmdsize;
    struct lc_str path;
};

struct source_version_command {
    uint32_t cmd, cmdsize;
    uint64_t version;
};

struct twolevel_hints_command {
    uint32_t cmd, cmdsize, offset, nhints;
};

struct version_min_command {
    uint32_t cmd, cmdsize, version, sdk;
};
#endif

/* OS X 10.10 <mach-o/getsect.h> & <mach-o/swap.h> */
const struct section_64 *getsectbynamefromheaderwithswap_64(struct mach_header_64 *mhp,
                                                            const char *segname,
                                                            const char *sectname,
                                                            int fSwap);
void swap_dyld_info_command(struct dyld_info_command *ed, enum NXByteOrder target_byte_sex);
void swap_encryption_command(struct encryption_info_command *ec, enum NXByteOrder target_byte_sex);
void swap_encryption_command_64(struct encryption_info_command_64 *ec, enum NXByteOrder target_byte_sex);
void swap_entry_point_command(struct entry_point_command *ep, enum NXByteOrder target_byte_sex);
void swap_linkedit_data_command(struct linkedit_data_command *ld, enum NXByteOrder target_byte_sex);
void swap_linker_option_command(struct linker_option_command *lo, enum NXByteOrder target_byte_sex);
void swap_rpath_command(struct rpath_command *rpath_cmd, enum NXByteOrder target_byte_sex);
void swap_source_version_command(struct source_version_command *sv, enum NXByteOrder target_byte_sex);
void swap_twolevel_hints_command(struct twolevel_hints_command *hints_cmd, enum NXByteOrder target_byte_sex);
void swap_version_min_command(struct version_min_command *ver_cmd, enum NXByteOrder target_byte_sex);

/* OS X 10.10 <simd/matrix.h> / libsystem_m vector & matrix math */
typedef float  at_float2 __attribute__((__ext_vector_type__(2)));
typedef float  at_float3 __attribute__((__ext_vector_type__(3)));
typedef float  at_float4 __attribute__((__ext_vector_type__(4)));
typedef double at_double2 __attribute__((__ext_vector_type__(2)));
typedef double at_double3 __attribute__((__ext_vector_type__(3)));
typedef double at_double4 __attribute__((__ext_vector_type__(4)));

typedef struct { at_float2 columns[2]; } at_matrix_float2x2;
typedef struct { at_float3 columns[3]; } at_matrix_float3x3;
typedef struct { at_float4 columns[4]; } at_matrix_float4x4;
typedef struct { at_double2 columns[2]; } at_matrix_double2x2;
typedef struct { at_double3 columns[3]; } at_matrix_double3x3;
typedef struct { at_double4 columns[4]; } at_matrix_double4x4;

at_float4 __sin_f4(at_float4 x);
at_float4 __cos_f4(at_float4 x);
at_double2 __sin_d2(at_double2 x);
at_double2 __cos_d2(at_double2 x);

at_matrix_float2x2 __invert_f2(at_matrix_float2x2 m);
at_matrix_float3x3 __invert_f3(at_matrix_float3x3 m);
at_matrix_float4x4 __invert_f4(at_matrix_float4x4 m);
at_matrix_double2x2 __invert_d2(at_matrix_double2x2 m);
at_matrix_double3x3 __invert_d3(at_matrix_double3x3 m);
at_matrix_double4x4 __invert_d4(at_matrix_double4x4 m);

extern const at_matrix_float2x2 matrix_identity_float2x2;
extern const at_matrix_float3x3 matrix_identity_float3x3;
extern const at_matrix_float4x4 matrix_identity_float4x4;
extern const at_matrix_double2x2 matrix_identity_double2x2;
extern const at_matrix_double3x3 matrix_identity_double3x3;
extern const at_matrix_double4x4 matrix_identity_double4x4;

#if defined(__cplusplus)
}
#endif

#endif /* AT_MACHO_SWAP_AND_SIMD_COMPATIBILITY_H */
