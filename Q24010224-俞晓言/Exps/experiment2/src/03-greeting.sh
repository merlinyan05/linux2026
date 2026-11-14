#!/bin/bash
# 无参数时读取系统小时；可传入两位小时来测试各分支。
if (( $# > 1 )); then # $# 是位置参数的个数。
    echo 'Usage: bash 03-greeting.sh [00-23]' >&2 # 将用法输出到标准错误。
    exit 2 # 非零退出状态表示输入错误。
fi # 结束参数数量检查。
hour=${1-$(date +%H)} # 没有第一个参数才读取当前小时；显式空参数留给后续检查拒绝。
if [[ ! $hour =~ ^([01][0-9]|2[0-3])$ ]]; then # =~ 用正则验证两位的 00 到 23。
    echo 'Hour must be 00-23.' >&2 # 拒绝非法小时，避免误入晚上分支。
    exit 2 # 用状态 2 表示参数错误。
fi # 结束合法性检查。
printf 'Hour: %s\n' "$hour" # 输出实际用于判断的小时。
case "$hour" in # case 将一个字符串依次匹配各个模式。
    0[1-9]|1[01]) echo 'Good morning !!' ;; # 按课件划分：01 到 11 点为上午。
    1[2-7]) echo 'Good afternoon !!' ;; # 12 到 17 点为下午；;; 结束本分支。
    *) echo 'Good evening !!' ;; # 其余合法小时，即 00 和 18 到 23 点为晚上。
esac # 结束 case 结构。
