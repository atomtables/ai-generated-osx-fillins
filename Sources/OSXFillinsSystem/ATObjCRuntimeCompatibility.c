#include "ATObjCRuntimeCompatibility.h"

#if defined(__APPLE__)
#include <dlfcn.h>

#if defined(__x86_64__)
const uintptr_t objc_debug_isa_class_mask  = 0x00007ffffffffff8ULL;
const uintptr_t objc_debug_isa_magic_mask  = 0x0000000000000001ULL;
const uintptr_t objc_debug_isa_magic_value = 0x0000000000000001ULL;
#else
const uintptr_t objc_debug_isa_class_mask  = 0xffffffffUL;
const uintptr_t objc_debug_isa_magic_mask  = 0x00000000UL;
const uintptr_t objc_debug_isa_magic_value = 0x00000000UL;
#endif

BOOL object_isClass(id obj)
{
    if (obj == nil) {
        return NO;
    }
    Class cls = object_getClass(obj);
    return cls != Nil && class_isMetaClass(cls);
}

Class objc_readClassPair(Class cls, const struct objc_image_info *info)
{
    typedef Class (*ATReadClassPairFn)(Class, const struct objc_image_info *);
    static ATReadClassPairFn nativeFn = NULL;
    static int probed = 0;

    if (!probed) {
        nativeFn = (ATReadClassPairFn)dlsym(RTLD_NEXT, "objc_readClassPair");
        probed = 1;
    }
    if (nativeFn != NULL) {
        return nativeFn(cls, info);
    }

    if (cls == Nil) {
        return Nil;
    }
    const char *name = class_getName(cls);
    if (name != NULL) {
        Class existing = objc_lookUpClass(name);
        if (existing != Nil) {
            return existing;
        }
    }
    objc_registerClassPair(cls);
    return cls;
}

#endif /* __APPLE__ */
