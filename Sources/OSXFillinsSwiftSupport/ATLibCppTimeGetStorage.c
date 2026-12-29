/* Compatibility exports for the 28 libc++.1.dylib __time_get_c_storage symbols
 * added in OS X 10.10. Uses libc++'s 64-bit little-endian short-string layout
 * (24 bytes: byte[0] = (len << 1), bytes[1..len] = UTF-8/ASCII payload) and
 * pre-initialized C++ ABI guard variables (= 1).
 */

#include <stdint.h>

#if defined(__APPLE__) && defined(__x86_64__)

typedef struct {
    uint8_t bytes[24];
} ATLibCppShortString;

/* Pre-initialized guard variables (value 1 = initialization complete). */
uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE3__XEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE3__cEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE3__rEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE3__xEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE7__am_pmEvE5am_pm = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE7__weeksEvE5weeks = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE8__monthsEvE6months = 1;

uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE3__XEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE3__cEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE3__rEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE3__xEvE1s = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE7__am_pmEvE5am_pm = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE7__weeksEvE5weeks = 1;
uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months = 1;

/* Narrow char C-locale strings (all <= 22 bytes, fit in libc++ SSO). */
#define AT_SSO_STR(s) { { (uint8_t)((sizeof(s) - 1) << 1), } }

const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIcE3__XEvE1s =
    {{ 16, '%','H',':','%','M',':','%','S', 0 }};
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIcE3__cEvE1s =
    {{ 40, '%','a',' ','%','b',' ','%','e',' ','%','H',':','%','M',':','%','S',' ','%','Y', 0 }};
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIcE3__rEvE1s =
    {{ 22, '%','I',':','%','M',':','%','S',' ','%','p', 0 }};
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIcE3__xEvE1s =
    {{ 16, '%','m','/','%','d','/','%','y', 0 }};

const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIcE7__am_pmEvE5am_pm[2] = {
    {{ 4, 'A','M', 0 }},
    {{ 4, 'P','M', 0 }},
};

const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIcE7__weeksEvE5weeks[14] = {
    {{ 12, 'S','u','n','d','a','y', 0 }},
    {{ 12, 'M','o','n','d','a','y', 0 }},
    {{ 14, 'T','u','e','s','d','a','y', 0 }},
    {{ 18, 'W','e','d','n','e','s','d','a','y', 0 }},
    {{ 16, 'T','h','u','r','s','d','a','y', 0 }},
    {{ 12, 'F','r','i','d','a','y', 0 }},
    {{ 16, 'S','a','t','u','r','d','a','y', 0 }},
    {{  6, 'S','u','n', 0 }},
    {{  6, 'M','o','n', 0 }},
    {{  6, 'T','u','e', 0 }},
    {{  6, 'W','e','d', 0 }},
    {{  6, 'T','h','u', 0 }},
    {{  6, 'F','r','i', 0 }},
    {{  6, 'S','a','t', 0 }},
};

const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIcE8__monthsEvE6months[24] = {
    {{ 14, 'J','a','n','u','a','r','y', 0 }},
    {{ 16, 'F','e','b','r','u','a','r','y', 0 }},
    {{ 10, 'M','a','r','c','h', 0 }},
    {{ 10, 'A','p','r','i','l', 0 }},
    {{  6, 'M','a','y', 0 }},
    {{  8, 'J','u','n','e', 0 }},
    {{  8, 'J','u','l','y', 0 }},
    {{ 12, 'A','u','g','u','s','t', 0 }},
    {{ 18, 'S','e','p','t','e','m','b','e','r', 0 }},
    {{ 14, 'O','c','t','o','b','e','r', 0 }},
    {{ 16, 'N','o','v','e','m','b','e','r', 0 }},
    {{ 16, 'D','e','c','e','m','b','e','r', 0 }},
    {{  6, 'J','a','n', 0 }},
    {{  6, 'F','e','b', 0 }},
    {{  6, 'M','a','r', 0 }},
    {{  6, 'A','p','r', 0 }},
    {{  6, 'M','a','y', 0 }},
    {{  6, 'J','u','n', 0 }},
    {{  6, 'J','u','l', 0 }},
    {{  6, 'A','u','g', 0 }},
    {{  6, 'S','e','p', 0 }},
    {{  6, 'O','c','t', 0 }},
    {{  6, 'N','o','v', 0 }},
    {{  6, 'D','e','c', 0 }},
};

/* Wide char C-locale strings (zero-initialized SSO storage matching ABI size).
 * For non-trivial wide format lookups, callers should link against the 10.10 libc++.1. */
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIwE3__XEvE1s = {{ 0 }};
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIwE3__cEvE1s = {{ 0 }};
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIwE3__rEvE1s = {{ 0 }};
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIwE3__xEvE1s = {{ 0 }};
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIwE7__am_pmEvE5am_pm[2] = { {{ 0 }}, {{ 0 }} };
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIwE7__weeksEvE5weeks[14] = { {{ 0 }} };
const ATLibCppShortString _ZZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months[24] = { {{ 0 }} };

#endif /* __APPLE__ && __x86_64__ */
