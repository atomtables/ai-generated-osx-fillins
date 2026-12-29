#include "ATRuntimeSupport.h"

#include <ctype.h>
#include <errno.h>
#include <stdlib.h>

static bool ATParseComponent(const char **cursor, long *outValue)
{
    const char *p = *cursor;
    char *end = NULL;
    long value = 0;

    if (p == NULL || !isdigit((unsigned char)*p)) {
        return false;
    }

    errno = 0;
    value = strtol(p, &end, 10);
    if (errno != 0 || end == p || value < 0) {
        return false;
    }

    *cursor = end;
    *outValue = value;
    return true;
}

bool ATParseOSVersionString(const char *versionString,
                            long *outMajor,
                            long *outMinor,
                            long *outPatch)
{
    const char *cursor = versionString;
    long major = 0;
    long minor = 0;
    long patch = 0;

    if (versionString == NULL || versionString[0] == '\0') {
        return false;
    }

    while (isspace((unsigned char)*cursor)) {
        cursor++;
    }

    if (!ATParseComponent(&cursor, &major)) {
        return false;
    }

    if (*cursor == '.') {
        cursor++;
        if (!ATParseComponent(&cursor, &minor)) {
            return false;
        }
    }

    if (*cursor == '.') {
        cursor++;
        if (!ATParseComponent(&cursor, &patch)) {
            return false;
        }
    }

    while (isspace((unsigned char)*cursor)) {
        cursor++;
    }

    if (*cursor != '\0') {
        return false;
    }

    if (outMajor != NULL) {
        *outMajor = major;
    }
    if (outMinor != NULL) {
        *outMinor = minor;
    }
    if (outPatch != NULL) {
        *outPatch = patch;
    }
    return true;
}

bool ATIsOSVersionAtLeast(long curMajor, long curMinor, long curPatch,
                          long reqMajor, long reqMinor, long reqPatch)
{
    if (curMajor != reqMajor) {
        return curMajor > reqMajor;
    }
    if (curMinor != reqMinor) {
        return curMinor > reqMinor;
    }
    return curPatch >= reqPatch;
}

bool ATGetSpoofedOSVersion(long *outMajor, long *outMinor, long *outPatch)
{
    const char *env = getenv("OSXFILLINS_SPOOF_OS");
    if (env == NULL || env[0] == '\0') {
        return false;
    }
    return ATParseOSVersionString(env, outMajor, outMinor, outPatch);
}
