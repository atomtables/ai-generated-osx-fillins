#include "ATCommonCryptoAndXattrCompatibility.h"

#include <errno.h>
#include <fcntl.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#if defined(__APPLE__)
#include <notify.h>
#endif

#define AT_XATTR_MAX_NAME_LEN 127

CCRNGStatus CCRandomGenerateBytes(void *bytes, size_t count)
{
    if (count == 0) {
        return kCCSuccess;
    }
    if (bytes == NULL) {
        return kCCParamError;
    }

    int fd = open("/dev/urandom", O_RDONLY);
    if (fd < 0) {
        return kCCRNGFailure;
    }

    uint8_t *cursor = (uint8_t *)bytes;
    size_t remaining = count;
    while (remaining > 0) {
        ssize_t n = read(fd, cursor, remaining);
        if (n < 0) {
            if (errno == EINTR) {
                continue;
            }
            close(fd);
            return kCCRNGFailure;
        }
        if (n == 0) {
            close(fd);
            return kCCRNGFailure;
        }
        cursor += (size_t)n;
        remaining -= (size_t)n;
    }

    close(fd);
    return kCCSuccess;
}

typedef struct ATXattrDefaultEntry {
    const char *name;
    xattr_flags_t flags;
    bool isPrefix;
} ATXattrDefaultEntry;

static const ATXattrDefaultEntry kATDefaultXattrTable[] = {
    { "com.apple.quarantine",                XATTR_FLAG_CONTENT_DEPENDENT, false },
    { "com.apple.TextEncoding",              XATTR_FLAG_CONTENT_DEPENDENT | XATTR_FLAG_SYNCABLE, false },
    { "com.apple.ResourceFork",              XATTR_FLAG_CONTENT_DEPENDENT, false },
    { "com.apple.FinderInfo",                0, false },
    { "com.apple.metadata:kMDItemWhereFroms", XATTR_FLAG_NO_EXPORT, false },
    { "com.apple.metadata:kMDLabel_",        XATTR_FLAG_NO_EXPORT, true },
    { "com.apple.metadata:",                 XATTR_FLAG_CONTENT_DEPENDENT, true },
    { "com.apple.lastuseddate#PS",           XATTR_FLAG_NO_EXPORT | XATTR_FLAG_SYNCABLE, false },
    { "com.apple.cs.",                       XATTR_FLAG_CONTENT_DEPENDENT, true },
    { "com.apple.decmpfs",                   XATTR_FLAG_NEVER_PRESERVE, false },
    { "com.apple.system.Security",           XATTR_FLAG_NEVER_PRESERVE, false },
    { "com.apple.genstore.",                 XATTR_FLAG_NEVER_PRESERVE, true },
};

static bool ATLookupDefaultXattrFlags(const char *name, xattr_flags_t *outFlags)
{
    size_t count = sizeof(kATDefaultXattrTable) / sizeof(kATDefaultXattrTable[0]);
    for (size_t i = 0; i < count; i++) {
        if (kATDefaultXattrTable[i].isPrefix) {
            if (strncmp(name, kATDefaultXattrTable[i].name, strlen(kATDefaultXattrTable[i].name)) == 0) {
                if (outFlags != NULL) {
                    *outFlags = kATDefaultXattrTable[i].flags;
                }
                return true;
            }
        } else {
            if (strcmp(name, kATDefaultXattrTable[i].name) == 0) {
                if (outFlags != NULL) {
                    *outFlags = kATDefaultXattrTable[i].flags;
                }
                return true;
            }
        }
    }
    return false;
}

static bool ATParseSuffixFlags(const char *hashPtr, xattr_flags_t *outFlags)
{
    if (hashPtr == NULL || hashPtr[0] != '#' || hashPtr[1] == '\0') {
        return false;
    }
    xattr_flags_t flags = 0;
    for (const char *p = hashPtr + 1; *p != '\0'; p++) {
        switch (*p) {
            case 'N': flags |= XATTR_FLAG_NO_EXPORT; break;
            case 'C': flags |= XATTR_FLAG_CONTENT_DEPENDENT; break;
            case 'P': flags |= XATTR_FLAG_NEVER_PRESERVE; break;
            case 'S': flags |= XATTR_FLAG_SYNCABLE; break;
            default:
                return false;
        }
    }
    if (outFlags != NULL) {
        *outFlags = flags;
    }
    return true;
}

xattr_flags_t xattr_flags_from_name(const char *name)
{
    if (name == NULL) {
        return 0;
    }
    const char *hash = strrchr(name, '#');
    xattr_flags_t parsed = 0;
    if (hash != NULL && ATParseSuffixFlags(hash, &parsed)) {
        return parsed;
    }
    xattr_flags_t defaults = 0;
    if (ATLookupDefaultXattrFlags(name, &defaults)) {
        return defaults;
    }
    return 0;
}

char *xattr_name_without_flags(const char *name)
{
    if (name == NULL) {
        errno = EINVAL;
        return NULL;
    }
    const char *hash = strrchr(name, '#');
    xattr_flags_t ignored = 0;
    size_t len = strlen(name);
    if (hash != NULL && ATParseSuffixFlags(hash, &ignored)) {
        len = (size_t)(hash - name);
    }
    char *copy = (char *)malloc(len + 1);
    if (copy == NULL) {
        errno = ENOMEM;
        return NULL;
    }
    memcpy(copy, name, len);
    copy[len] = '\0';
    return copy;
}

char *xattr_name_with_flags(const char *name, xattr_flags_t flags)
{
    if (name == NULL) {
        errno = EINVAL;
        return NULL;
    }

    char *base = xattr_name_without_flags(name);
    if (base == NULL) {
        return NULL;
    }

    size_t baseLen = strlen(base);
    xattr_flags_t defaults = 0;
    bool hasDefault = ATLookupDefaultXattrFlags(base, &defaults);
    if (flags == 0 || (hasDefault && defaults == flags)) {
        if (baseLen > AT_XATTR_MAX_NAME_LEN) {
            free(base);
            errno = ENAMETOOLONG;
            return NULL;
        }
        return base;
    }

    char suffix[8];
    size_t sLen = 0;
    suffix[sLen++] = '#';
    if (flags & XATTR_FLAG_NO_EXPORT)         suffix[sLen++] = 'N';
    if (flags & XATTR_FLAG_CONTENT_DEPENDENT) suffix[sLen++] = 'C';
    if (flags & XATTR_FLAG_NEVER_PRESERVE)    suffix[sLen++] = 'P';
    if (flags & XATTR_FLAG_SYNCABLE)          suffix[sLen++] = 'S';
    suffix[sLen] = '\0';

    if (baseLen + sLen > AT_XATTR_MAX_NAME_LEN) {
        free(base);
        errno = ENAMETOOLONG;
        return NULL;
    }

    char *out = (char *)malloc(baseLen + sLen + 1);
    if (out == NULL) {
        free(base);
        errno = ENOMEM;
        return NULL;
    }
    memcpy(out, base, baseLen);
    memcpy(out + baseLen, suffix, sLen + 1);
    free(base);
    return out;
}

int xattr_intent_with_flags(xattr_operation_intent_t intent, xattr_flags_t flags)
{
    if (flags & XATTR_FLAG_NEVER_PRESERVE) {
        return 0;
    }
    switch (intent) {
        case XATTR_OPERATION_INTENT_COPY:
            return 1;
        case XATTR_OPERATION_INTENT_SAVE:
            return (flags & XATTR_FLAG_CONTENT_DEPENDENT) ? 0 : 1;
        case XATTR_OPERATION_INTENT_SHARE:
            return (flags & XATTR_FLAG_NO_EXPORT) ? 0 : 1;
        case XATTR_OPERATION_INTENT_SYNC:
            return (flags & XATTR_FLAG_SYNCABLE) ? 1 : 0;
        default:
            return 0;
    }
}

int xattr_preserve_for_intent(const char *name, xattr_operation_intent_t intent)
{
    if (name == NULL) {
        return 0;
    }
    return xattr_intent_with_flags(intent, xattr_flags_from_name(name));
}

#if defined(__APPLE__)

bool notify_is_valid_token(int val)
{
    if (val < 0) {
        return false;
    }
    uint64_t state = 0;
    return notify_get_state(val, &state) == NOTIFY_STATUS_OK;
}

int32_t OSAtomicIncrement32(volatile int32_t *theValue)
{
    return __sync_add_and_fetch(theValue, 1);
}

int32_t OSAtomicIncrement32Barrier(volatile int32_t *theValue)
{
    return __sync_add_and_fetch(theValue, 1);
}

int32_t OSAtomicDecrement32(volatile int32_t *theValue)
{
    return __sync_sub_and_fetch(theValue, 1);
}

int32_t OSAtomicDecrement32Barrier(volatile int32_t *theValue)
{
    return __sync_sub_and_fetch(theValue, 1);
}

int64_t OSAtomicIncrement64(volatile int64_t *theValue)
{
    return __sync_add_and_fetch(theValue, 1);
}

int64_t OSAtomicIncrement64Barrier(volatile int64_t *theValue)
{
    return __sync_add_and_fetch(theValue, 1);
}

int64_t OSAtomicDecrement64(volatile int64_t *theValue)
{
    return __sync_sub_and_fetch(theValue, 1);
}

int64_t OSAtomicDecrement64Barrier(volatile int64_t *theValue)
{
    return __sync_sub_and_fetch(theValue, 1);
}

#endif /* __APPLE__ */
