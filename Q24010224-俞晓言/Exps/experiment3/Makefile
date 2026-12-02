# 默认使用 gcc，可通过 make CC=clang 改用其他编译器。
CC = gcc
# 用 C11 编译并开启常见告警。
CFLAGS ?= -std=c11 -Wall -Wextra -Wpedantic -O2
# 三个可执行文件和对应的目标文件。
PROGRAMS = show_text list_directory change_directory
OBJECTS = $(PROGRAMS:%=build/%.o)

.PHONY: all clean
all: $(PROGRAMS)

# 显式保留 .o，以便观察第一阶段和单独清理。
$(OBJECTS): build/%.o: src/%.c | build
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

# 链接时只使用 .o，$< 是前置文件，$@ 是目标文件。
$(PROGRAMS): %: build/%.o
	$(CC) $(LDFLAGS) $< $(LDLIBS) -o $@

# 先建立存放中间文件的目录。
build:
	mkdir -p $@

# 题目要求清理 .o，可执行文件仍可运行。
clean:
	$(RM) $(OBJECTS)
