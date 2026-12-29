#include "ATPosixAtCompatibility.h"

#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#if defined(__APPLE__)
#include <sys/attr.h>
#endif
#include <unistd.h>

const char * const kOSThermalNotificationPressureLevelName =
    "com.apple.system.thermalpressurelevel";

int ATJoinAtPath(const char *dirPath, const char *relPath, char *outPath, size_t outSize)
{
    if (relPath == NULL || outPath == NULL || outSize == 0) {
        errno = EINVAL;
        return -1;
    }
    if (relPath[0] == '\0') {
        errno = ENOENT;
        return -1;
    }
    if (relPath[0] == '/' || dirPath == NULL) {
        size_t len = strlen(relPath);
        if (len >= outSize) {
            errno = ENAMETOOLONG;
            return -1;
        }
        memcpy(outPath, relPath, len + 1);
        return 0;
    }

    size_t dirLen = strlen(dirPath);
    size_t relLen = strlen(relPath);
    bool needsSlash = (dirLen > 0 && dirPath[dirLen - 1] != '/');
    size_t total = dirLen + (needsSlash ? 1 : 0) + relLen;
    if (total >= outSize) {
        errno = ENAMETOOLONG;
        return -1;
    }

    memcpy(outPath, dirPath, dirLen);
    size_t pos = dirLen;
    if (needsSlash) {
        outPath[pos++] = '/';
    }
    memcpy(outPath + pos, relPath, relLen + 1);
    return 0;
}

#if defined(__APPLE__)

static int ATResolveAtPath(int dirfd, const char *path, char outPath[PATH_MAX])
{
    if (path == NULL) {
        errno = EFAULT;
        return -1;
    }
    if (path[0] == '\0') {
        errno = ENOENT;
        return -1;
    }
    if (path[0] == '/' || dirfd == AT_FDCWD) {
        return ATJoinAtPath(NULL, path, outPath, PATH_MAX);
    }

    struct stat st;
    if (fstat(dirfd, &st) != 0) {
        return -1;
    }
    if (!S_ISDIR(st.st_mode)) {
        errno = ENOTDIR;
        return -1;
    }

    char dirPath[PATH_MAX];
    if (fcntl(dirfd, F_GETPATH, dirPath) != 0) {
        return -1;
    }
    return ATJoinAtPath(dirPath, path, outPath, PATH_MAX);
}

int openat(int fd, const char *path, int oflag, ...)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    if ((oflag & O_CREAT) != 0) {
        va_list ap;
        va_start(ap, oflag);
        mode_t mode = (mode_t)va_arg(ap, int);
        va_end(ap);
        return open(resolved, oflag, mode);
    }
    return open(resolved, oflag);
}

int faccessat(int fd, const char *path, int mode, int flag)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    if (flag & ~(AT_EACCESS | AT_SYMLINK_NOFOLLOW)) {
        errno = EINVAL;
        return -1;
    }
    if (flag & AT_SYMLINK_NOFOLLOW) {
        struct stat st;
        if (lstat(resolved, &st) != 0) {
            return -1;
        }
        if (S_ISLNK(st.st_mode)) {
            if (mode == F_OK) {
                return 0;
            }
            /* Check permission bits directly for symlink itself */
            uid_t uid = (flag & AT_EACCESS) ? geteuid() : getuid();
            gid_t gid = (flag & AT_EACCESS) ? getegid() : getgid();
            if (uid == 0) {
                return 0;
            }
            mode_t shift = (st.st_uid == uid) ? 6 : (st.st_gid == gid ? 3 : 0);
            if (((mode & R_OK) && !((st.st_mode >> shift) & 4)) ||
                ((mode & W_OK) && !((st.st_mode >> shift) & 2)) ||
                ((mode & X_OK) && !((st.st_mode >> shift) & 1))) {
                errno = EACCES;
                return -1;
            }
            return 0;
        }
    }
    return access(resolved, mode);
}

int fchmodat(int fd, const char *path, mode_t mode, int flag)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    if (flag & ~AT_SYMLINK_NOFOLLOW) {
        errno = EINVAL;
        return -1;
    }
    if (flag & AT_SYMLINK_NOFOLLOW) {
        return lchmod(resolved, mode);
    }
    return chmod(resolved, mode);
}

int fchownat(int fd, const char *path, uid_t owner, gid_t group, int flag)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    if (flag & ~AT_SYMLINK_NOFOLLOW) {
        errno = EINVAL;
        return -1;
    }
    if (flag & AT_SYMLINK_NOFOLLOW) {
        return lchown(resolved, owner, group);
    }
    return chown(resolved, owner, group);
}

int fstatat(int fd, const char *path, struct stat *buf, int flag)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    if (flag & ~AT_SYMLINK_NOFOLLOW) {
        errno = EINVAL;
        return -1;
    }
    if (flag & AT_SYMLINK_NOFOLLOW) {
        return lstat(resolved, buf);
    }
    return stat(resolved, buf);
}

int linkat(int fd1, const char *name1, int fd2, const char *name2, int flag)
{
    char src[PATH_MAX];
    char dst[PATH_MAX];
    if (ATResolveAtPath(fd1, name1, src) != 0 ||
        ATResolveAtPath(fd2, name2, dst) != 0) {
        return -1;
    }
    if (flag & ~AT_SYMLINK_FOLLOW) {
        errno = EINVAL;
        return -1;
    }
    if (flag & AT_SYMLINK_FOLLOW) {
        char realSrc[PATH_MAX];
        if (realpath(src, realSrc) == NULL) {
            return -1;
        }
        return link(realSrc, dst);
    }
    return link(src, dst);
}

int mkdirat(int fd, const char *path, mode_t mode)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    return mkdir(resolved, mode);
}

ssize_t readlinkat(int fd, const char *path, char *buf, size_t bufsize)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    return readlink(resolved, buf, bufsize);
}

int renameat(int fromfd, const char *from, int tofd, const char *to)
{
    char src[PATH_MAX];
    char dst[PATH_MAX];
    if (ATResolveAtPath(fromfd, from, src) != 0 ||
        ATResolveAtPath(tofd, to, dst) != 0) {
        return -1;
    }
    return rename(src, dst);
}

int symlinkat(const char *name1, int fd, const char *name2)
{
    char dst[PATH_MAX];
    if (name1 == NULL) {
        errno = EFAULT;
        return -1;
    }
    if (ATResolveAtPath(fd, name2, dst) != 0) {
        return -1;
    }
    return symlink(name1, dst);
}

int unlinkat(int fd, const char *path, int flag)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    if (flag & ~AT_REMOVEDIR) {
        errno = EINVAL;
        return -1;
    }
    if (flag & AT_REMOVEDIR) {
        return rmdir(resolved);
    }
    return unlink(resolved);
}

int getattrlistat(int fd, const char *path, void *attrList, void *attrBuf,
                  size_t attrBufSize, unsigned long options)
{
    char resolved[PATH_MAX];
    if (ATResolveAtPath(fd, path, resolved) != 0) {
        return -1;
    }
    return getattrlist(resolved, attrList, attrBuf, attrBufSize, options);
}

int getattrlistbulk(int dirfd, void *attrList, void *attrBuf,
                    size_t attrBufSize, uint64_t options)
{
    if (attrList == NULL || attrBuf == NULL || attrBufSize < sizeof(uint32_t)) {
        errno = EINVAL;
        return -1;
    }

    struct stat st;
    if (fstat(dirfd, &st) != 0) {
        return -1;
    }
    if (!S_ISDIR(st.st_mode)) {
        errno = ENOTDIR;
        return -1;
    }

    char dirPath[PATH_MAX];
    if (fcntl(dirfd, F_GETPATH, dirPath) != 0) {
        return -1;
    }

    DIR *dir = opendir(dirPath);
    if (dir == NULL) {
        return -1;
    }

    uint8_t *cursor = (uint8_t *)attrBuf;
    size_t remaining = attrBufSize;
    int count = 0;
    unsigned long glOptions = (unsigned long)(options & 0xffffffffUL);
    struct dirent *ent = NULL;

    while ((ent = readdir(dir)) != NULL) {
        if (strcmp(ent->d_name, ".") == 0 || strcmp(ent->d_name, "..") == 0) {
            continue;
        }
        char entryPath[PATH_MAX];
        if (ATJoinAtPath(dirPath, ent->d_name, entryPath, sizeof(entryPath)) != 0) {
            continue;
        }
        if (remaining < sizeof(uint32_t) + 8) {
            break;
        }
        uint8_t tempBuf[4096];
        if (getattrlist(entryPath, attrList, tempBuf, sizeof(tempBuf), glOptions) != 0) {
            continue;
        }
        uint32_t entryLen = 0;
        memcpy(&entryLen, tempBuf, sizeof(entryLen));
        if (entryLen == 0 || entryLen > sizeof(tempBuf)) {
            continue;
        }
        size_t alignedLen = (entryLen + 7U) & ~7U;
        if (alignedLen > remaining) {
            break;
        }
        memcpy(cursor, tempBuf, entryLen);
        if (alignedLen > entryLen) {
            memset(cursor + entryLen, 0, alignedLen - entryLen);
        }
        cursor += alignedLen;
        remaining -= alignedLen;
        count++;
    }

    closedir(dir);
    return count;
}

DIR *fdopendir(int fd)
{
    struct stat st;
    if (fstat(fd, &st) != 0) {
        return NULL;
    }
    if (!S_ISDIR(st.st_mode)) {
        errno = ENOTDIR;
        return NULL;
    }

    char dirPath[PATH_MAX];
    if (fcntl(fd, F_GETPATH, dirPath) != 0) {
        return NULL;
    }

    DIR *dir = opendir(dirPath);
    if (dir != NULL) {
        close(fd);
    }
    return dir;
}

/* OS X 10.10 headers apply __DARWIN_INODE64 / __DARWIN_ALIAS_I to fstatat and
 * fdopendir, so real 10.10 x86_64 binaries bind to _fstatat$INODE64 and
 * _fdopendir$INODE64 rather than the undecorated symbol names. On x86_64,
 * MacOSX10.9.sdk already defaults to 64-bit inodes (__DARWIN_64_BIT_INO_T=1). */
#if defined(__x86_64__)
extern int at_fstatat_inode64(int fd, const char *path, struct stat *buf, int flag)
    __asm__("_fstatat$INODE64");
extern DIR *at_fdopendir_inode64(int fd)
    __asm__("_fdopendir$INODE64");

int at_fstatat_inode64(int fd, const char *path, struct stat *buf, int flag)
{
    return fstatat(fd, path, buf, flag);
}

DIR *at_fdopendir_inode64(int fd)
{
    return fdopendir(fd);
}
#endif

#endif /* __APPLE__ */
