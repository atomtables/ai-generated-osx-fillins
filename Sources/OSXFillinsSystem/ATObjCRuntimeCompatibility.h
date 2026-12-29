#ifndef AT_OBJC_RUNTIME_COMPATIBILITY_H
#define AT_OBJC_RUNTIME_COMPATIBILITY_H

#if defined(__APPLE__)
#include <objc/objc.h>
#include <objc/runtime.h>
#include <stdint.h>

#if defined(__cplusplus)
extern "C" {
#endif

struct objc_image_info;

/* OS X 10.10 <objc/runtime.h> */
BOOL object_isClass(id obj);

/* OS X 10.10 SPI required by Swift 1.x/2.x runtimes (libswiftCore.dylib) */
Class objc_readClassPair(Class cls, const struct objc_image_info *info);

/* OS X 10.10 non-pointer isa metadata masks (x86_64 objc4-646) */
extern const uintptr_t objc_debug_isa_class_mask;
extern const uintptr_t objc_debug_isa_magic_mask;
extern const uintptr_t objc_debug_isa_magic_value;

#if defined(__cplusplus)
}
#endif

#endif /* __APPLE__ */
#endif /* AT_OBJC_RUNTIME_COMPATIBILITY_H */
