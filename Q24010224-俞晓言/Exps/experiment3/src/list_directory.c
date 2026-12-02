/* 实验 3.2：逐个读取当前目录中的名称。 */
#define _POSIX_C_SOURCE 200809L /* 启用 POSIX 接口声明。 */
#include <dirent.h> /* 提供目录流和目录项接口。 */
#include <errno.h>  /* 用于区分 readdir 的结束与出错。 */
#include <stdio.h>  /* 提供输出和错误报告函数。 */
#include <stdlib.h> /* 提供退出状态常量。 */
#include <string.h> /* 提供字符串比较函数。 */

int main(void) /* 当前目录由系统提供，无需命令行参数。 */
{
    DIR *dir = opendir("."); /* 打开当前工作目录的目录流。 */
    if (dir == NULL) { /* 无法打开目录时报告原因。 */
        perror("opendir");
        return EXIT_FAILURE;
    }

    int status = EXIT_SUCCESS; /* 保存遍历、输出和关闭的整体状态。 */
    for (;;) { /* 一直读到目录结束或发生错误。 */
        errno = 0; /* 读取前清零，避免把以前的错误当成这次错误。 */
        struct dirent *entry = readdir(dir); /* 获取下一条目录项。 */
        if (entry == NULL) { /* NULL 同时用于遍历结束和读错误。 */
            if (errno != 0) { /* 只有读错误才会设置 errno。 */
                perror("readdir");
                status = EXIT_FAILURE;
            }
            break; /* 结束目录遍历。 */
        }
        const char *name = entry->d_name; /* d_name 保存当前目录项的名称。 */
        if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0) {
            continue; /* 跳过当前目录和父目录的特殊名称，保留隐藏文件。 */
        }
        if (puts(name) == EOF) { /* 每个目录项占一行，无需判断文件类型。 */
            perror("stdout");
            status = EXIT_FAILURE;
            break;
        }
    }
    if (closedir(dir) == -1) { /* 关闭目录流并检查错误。 */
        perror("closedir");
        status = EXIT_FAILURE;
    }
    if (fflush(stdout) == EOF) { /* 检查可能延迟到缓冲刷新时的输出错误。 */
        perror("fflush");
        status = EXIT_FAILURE;
    }
    return status; /* 保留任何已经发生的错误。 */
}
