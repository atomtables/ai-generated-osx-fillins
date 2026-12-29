/*
 * libcpp_abi_probe.c — Pure-C Mach-O probe compiled strictly against
 * MacOSX10.10.sdk (-mmacosx-version-min=10.10 -lc++) to verify two-level
 * namespace resolution of OS X 10.10's 28 libc++.1.dylib __time_get_c_storage
 * symbols on Linux (where full libc++ headers are not bundled in the SDK).
 */

#include <stdint.h>
#include <stdio.h>

extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE3__XEvE1s[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE3__cEvE1s[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE3__rEvE1s[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE3__xEvE1s[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE7__am_pmEvE5am_pm[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE7__weeksEvE5weeks[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIcE8__monthsEvE6months[];
extern const uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE3__XEvE1s;
extern const uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE7__weeksEvE5weeks;
extern const uint64_t _ZGVZNKSt3__120__time_get_c_storageIcE8__monthsEvE6months;

extern const uint8_t _ZZNKSt3__120__time_get_c_storageIwE3__XEvE1s[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIwE7__weeksEvE5weeks[];
extern const uint8_t _ZZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months[];
extern const uint64_t _ZGVZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months;

int main(void)
{
    uintptr_t sum = 0;
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIcE3__XEvE1s[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIcE3__cEvE1s[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIcE3__rEvE1s[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIcE3__xEvE1s[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIcE7__am_pmEvE5am_pm[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIcE7__weeksEvE5weeks[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIcE8__monthsEvE6months[0];
    sum += (uintptr_t)_ZGVZNKSt3__120__time_get_c_storageIcE3__XEvE1s;
    sum += (uintptr_t)_ZGVZNKSt3__120__time_get_c_storageIcE7__weeksEvE5weeks;
    sum += (uintptr_t)_ZGVZNKSt3__120__time_get_c_storageIcE8__monthsEvE6months;
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIwE3__XEvE1s[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIwE7__weeksEvE5weeks[0];
    sum += (uintptr_t)_ZZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months[0];
    sum += (uintptr_t)_ZGVZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months;
    printf("YosemiteCppProbe: checksum=%lu\n", (unsigned long)sum);
    return (sum > 0) ? 0 : 1;
}
