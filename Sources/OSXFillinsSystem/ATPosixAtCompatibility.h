#ifndef AT_POSIX_AT_COMPATIBILITY_H
#define AT_POSIX_AT_COMPATIBILITY_H

#include <dirent.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <sys/stat.h>
#include <sys/types.h>

#if defined(__cplusplus)
extern "C" {
#endif

#if !defined(AT_FDCWD)
#define AT_FDCWD (-2)
#endif
#if !defined(AT_EACCESS)
#define AT_EACCESS 0x0010
#endif
#if !defined(AT_SYMLINK_NOFOLLOW)
#define AT_SYMLINK_NOFOLLOW 0x0020
#endif
#if !defined(AT_SYMLINK_FOLLOW)
#define AT_SYMLINK_FOLLOW 0x0040
#endif
#if !defined(AT_REMOVEDIR)
#define AT_REMOVEDIR 0x0080
#endif

/* Portable path-join helper (tested natively on Linux). */
int ATJoinAtPath(const char *dirPath, const char *relPath, char *outPath, size_t outSize);

/* OS X 10.10 <libkern/OSThermalNotification.h> */
extern const char * const kOSThermalNotificationPressureLevelName;

#if defined(__APPLE__)
int openat(int fd, const char *path, int oflag, ...);
int faccessat(int fd, const char *path, int mode, int flag);
int fchmodat(int fd, const char *path, mode_t mode, int flag);
int fchownat(int fd, const char *path, uid_t owner, gid_t group, int flag);
int fstatat(int fd, const char *path, struct stat *buf, int flag);
int linkat(int fd1, const char *name1, int fd2, const char *name2, int flag);
int mkdirat(int fd, const char *path, mode_t mode);
ssize_t readlinkat(int fd, const char *path, char *buf, size_t bufsize);
int renameat(int fromfd, const char *from, int tofd, const char *to);
int symlinkat(const char *name1, int fd, const char *name2);
int unlinkat(int fd, const char *path, int flag);
int getattrlistat(int fd, const char *path, void *attrList, void *attrBuf,
                  size_t attrBufSize, unsigned long options);
int getattrlistbulk(int dirfd, void *attrList, void *attrBuf,
                    size_t attrBufSize, uint64_t options);
DIR *fdopendir(int fd);
#endif

#if defined(__cplusplus)
}
#endif

#endif /* AT_POSIX_AT_COMPATIBILITY_H */
