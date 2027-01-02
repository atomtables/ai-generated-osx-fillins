//
//  ATAVFoundationCompatibility.cpp
//  OSXFillins
//
//  Created by Adithiya Venkatakrishnan on 31/12/2026.
//  Copyright (c) 2026 atomtables. All rights reserved.
//

#include <functional>
#include <typeinfo>

// Forces Clang/libc++ (ABI v1) to emit weak external definitions for:
//   __ZTINSt3__117bad_function_callE (typeinfo)
//   __ZTSNSt3__117bad_function_callE (typeinfo name)
//   __ZTVNSt3__117bad_function_callE (vtable)
__attribute__((used))
static const std::type_info* const force_bad_function_call_rtti =
&typeid(std::bad_function_call);

__attribute__((used))
static void force_bad_function_call_vtable() {
    throw std::bad_function_call();
}