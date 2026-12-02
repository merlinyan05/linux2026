/* 实验 3.1：用 C 标准 I/O 库逐字节显示文本文件。 */
#include <stdio.h>  /* 声明 FILE、fopen、fgetc 和 fputc。 */
#include <stdlib.h> /* 提供表示成功和失败的退出状态。 */

int main(int argc, char *argv[]) /* 接收命令行参数。 */
{
    if (argc != 2) { /* 程序名之外需要恰好一个文件路径。 */
        fprintf(stderr, "Usage: %s TEXT_FILE\n", argv[0]); /* 用法写入标准错误。 */
        return EXIT_FAILURE; /* 参数错误时结束。 */
    }
    FILE *input = fopen(argv[1], "r"); /* 以只读文本模式打开文件。 */
    if (input == NULL) { /* 打开失败时没有有效文件流。 */
        perror(argv[1]); /* 显示路径及系统错误原因。 */
        return EXIT_FAILURE; /* 无法继续读取。 */
    }

    int status = EXIT_SUCCESS; /* 默认成功，任一步出错时改为失败。 */
    int ch; /* 用 int 区分所有字节值与 EOF。 */
    while ((ch = fgetc(input)) != EOF) { /* 每次取一个字节。 */
        if (fputc(ch, stdout) == EOF) { /* 写给标准输出并检查失败。 */
            perror("stdout"); /* 报告写入错误。 */
            status = EXIT_FAILURE; /* 记录失败并停止复制。 */
            break;
        }
    }
    if (ferror(input)) { /* EOF 也可能来自读错误，用 ferror 区分。 */
        perror(argv[1]); /* 显示读错误。 */
        status = EXIT_FAILURE; /* 把读错误反映到退出状态。 */
    }
    if (fclose(input) == EOF) { /* 关闭已打开的输入流。 */
        perror("fclose"); /* 报告关闭失败。 */
        status = EXIT_FAILURE;
    }
    if (fflush(stdout) == EOF) { /* 刷出缓冲，检查最后一次写入。 */
        perror("fflush"); /* 报告缓冲刷出失败。 */
        status = EXIT_FAILURE;
    }
    return status; /* 将最终状态交给调用者。 */
}
