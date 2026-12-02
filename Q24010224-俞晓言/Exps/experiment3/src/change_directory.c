/* 实验 3.3：改变本进程的工作目录并展示变化。 */
#define _POSIX_C_SOURCE 200809L /* 启用 POSIX 接口声明。 */
#include <errno.h>  /* 提供 errno 和 ERANGE。 */
#include <stdio.h>  /* 提供 printf、fprintf 和 perror。 */
#include <stdlib.h> /* 提供 realloc、free 和退出状态常量。 */
#include <unistd.h> /* 声明 getcwd 和 chdir。 */

static char *current_directory(void) /* 返回动态分配的路径，调用方负责释放。 */
{
    size_t capacity = 256; /* 从常见路径长度开始尝试。 */
    char *buffer = NULL; /* realloc(NULL, n) 等价于分配一块新内存。 */
    for (;;) { /* 当缓冲不足时重试。 */
        char *next = realloc(buffer, capacity); /* 先保留原指针，以便失败时释放。 */
        if (next == NULL) {
            int error = errno; /* 保存分配失败的原因。 */
            free(buffer); /* 释放此前的缓冲。 */
            errno = error; /* 恢复错误原因给调用方。 */
            return NULL;
        }
        buffer = next; /* 更新为当前有效缓冲。 */
        if (getcwd(buffer, capacity) != NULL) { /* 写入当前目录的绝对路径。 */
            return buffer; /* 由调用方释放。 */
        }
        int error = errno; /* 保存 getcwd 的错误原因。 */
        if (error != ERANGE || capacity > (size_t)-1 / 2) {
            free(buffer); /* 非缓冲不足错误或容量无法再扩大。 */
            errno = error; /* 保留 getcwd 的具体错误。 */
            return NULL;
        }
        capacity *= 2; /* 缓冲不足时扩大容量。 */
    }
}

int main(int argc, char *argv[]) /* argv[1] 是要进入的目录。 */
{
    if (argc != 2) {
        fprintf(stderr, "Usage: %s DIRECTORY\n", argv[0]); /* 提示传入一个路径。 */
        return EXIT_FAILURE;
    }
    char *before = current_directory(); /* 先保存切换前的绝对路径。 */
    if (before == NULL) {
        perror("getcwd before chdir"); /* 读取失败后退出。 */
        return EXIT_FAILURE;
    }
    printf("Before: %s\n", before); /* 输出本进程的初始目录。 */
    free(before); /* 第一段路径用完即释放。 */
    if (chdir(argv[1]) == -1) { /* 仅改变调用进程的工作目录。 */
        perror(argv[1]); /* 目标不存在、不可进入或不是目录时报告原因。 */
        return EXIT_FAILURE;
    }
    char *after = current_directory(); /* 切换后再次读取绝对路径。 */
    if (after == NULL) {
        perror("getcwd after chdir"); /* 切换成功但目录查询失败。 */
        return EXIT_FAILURE;
    }
    printf("After:  %s\n", after); /* 用前后路径直接验证切换结果。 */
    free(after); /* 释放第二段路径。 */
    return EXIT_SUCCESS; /* 父 Shell 的工作目录保留。 */
}
