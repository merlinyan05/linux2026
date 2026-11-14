#!/bin/bash
# 函数返回 0 表示是素数，返回 1 表示不是素数，遵循 Shell 的成功状态约定。
prime() { # 定义函数，函数内的 $1 是传入函数的第一个参数。
    local n=$1 j=2 # local 将变量限制在函数内，避免修改外层同名变量。
    if (( n < 2 )); then # 负数、0、1 都不是素数。
        return 1 # 立即返回“不是素数”。
    fi # 结束边界值检查。
    while (( j <= n / j )); do # 只检查到平方根；用除法形式避免 j*j 溢出。
        if (( n % j == 0 )); then # % 计算余数，余数为零说明存在非平凡因子。
            return 1 # 找到因子就结束函数。
        fi # 结束整除判断。
        j=$((j + 1)) # 尝试下一个除数。
    done # 循环结束仍未发现因子。
    return 0 # 返回成功状态，表示该数是素数。
} # 函数定义结束。
if (( $# != 1 )) || [[ ! $1 =~ ^-?(0|[1-9][0-9]{0,8})$ ]]; then # 只接受一个符合约定的整数。
    echo 'Usage: bash 07-prime.sh INTEGER (at most 9 digits; no leading zeros)' >&2 # 显示用法。
    exit 2 # 参数错误与“非素数”区分。
fi # 参数验证结束。
if prime "$1"; then # 调用函数，if 直接检查它的退出状态。
    printf '%s is a prime!\n' "$1" # 状态为 0 时输出是素数。
else # 状态为 1 时进入非素数分支。
    printf '%s is not a prime!\n' "$1" # 输出不是素数。
fi # 结束调用结果判断。
