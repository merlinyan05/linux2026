#!/bin/bash
# 根据编号展示一部分实验，所有示例均执行 src 中的实际脚本。
set -eu # 出错立即退出，未定义变量作为错误处理。
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd) # 定位实验根目录。
run() { printf '$ '; printf '%q ' "$@"; printf '\n'; "$@"; } # 先显示命令，再执行并显示输出。
printf 'Q24010224 俞晓言 - Experiment 2 / %s\n' "${1:-all}" # 标明实验身份和章节。
case ${1:-all} in # 选择本次演示章节。
    1) run bash "$root/src/01-variables.sh" ;; # 验证父子 Shell 的变量继承。
    2) # 创建独立的引号实验目录。
        fixture=$(mktemp -d /tmp/exp2-quotes-demo.XXXXXX) # 避免改动用户已有文件。
        touch "$fixture/alpha.txt" "$fixture/two words.txt" # 准备两个测试文件。
        cd "$fixture" # 切换到只有测试文件的目录。
        run bash "$root/src/02-quotes.sh" ;; # 展示引号和命令替换结果。
    3) # 同时展示当前时间和各时段边界。
        run date -Iseconds # 显示虚拟机系统时间。
        run bash "$root/src/03-greeting.sh" # 无参数时使用系统小时。
        for hour in 00 01 11 12 17 18 23; do run bash "$root/src/03-greeting.sh" "$hour"; done ;; # 覆盖分界点。
    4) # 用标准输入模拟交互输入。
        for pair in '8 2' '2 8' '5 5' '-3 0'; do # 覆盖大于、小于、等于和负数。
            printf '$ compare input: %s\n' "$pair" # 显示当前输入。
            printf '%s\n' ${pair} | bash "$root/src/04-compare.sh" # 每行传入一个整数。
        done ;; # 结束比较演示。
    5) # 展示默认数据、全负数和超过旧初值的数据。
        run bash "$root/src/05-minimum.sh" # 课件数据应得到 -3。
        run bash "$root/src/05-minimum.sh" 20000 30000 # 验证不依赖 10000 初值。
        run bash "$root/src/05-minimum.sh" -7 -8 -1 ;; # 验证负数数据。
    6) # 演示空目录及混合目录。
        fixture=$(mktemp -d /tmp/exp2-exec-demo.XXXXXX) # 创建专用空目录。
        cd "$fixture" # 在当前目录统计，不递归。
        run bash "$root/src/06-count-executable.sh" # 空目录输出零。
        touch run.sh 'two words.sh' .hidden-run plain.txt # 创建普通测试文件。
        chmod 755 run.sh 'two words.sh' .hidden-run # 三个文件增加执行权限。
        chmod 644 plain.txt # 普通文本文件不增加执行权限。
        mkdir directory # 创建不能计入普通文件数量的目录。
        run ls -la # 展示实际权限和隐藏文件。
        run bash "$root/src/06-count-executable.sh" ;; # 应只统计三个可执行普通文件。
    7) # 展示素数、合数及边界值。
        for n in -3 0 1 2 3 4 9 25 29; do run bash "$root/src/07-prime.sh" "$n"; done ;; # 每次调用函数判断。
    8) # 执行自动化测试摘要。
        python3 "$root/tests/test_scripts.py" | python3 -c 'import json,sys; r=json.load(sys.stdin); print("PASS: %d / %d checks" % (r["passed"],r["total"]))' ;; # 输出通过数量。
    *) echo 'Usage: bash tests/demo.sh 1..8' >&2; exit 2 ;; # 拒绝未知章节。
esac # 结束章节选择。
