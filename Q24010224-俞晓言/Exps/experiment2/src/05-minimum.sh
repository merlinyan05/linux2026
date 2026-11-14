#!/bin/bash
# 无参数时使用课件数据；传入参数时比较指定的数据。
if (( $# == 0 )); then # 没有位置参数时加载默认测试数据。
    set -- 8 2 18 0 -3 87 # set -- 重设位置参数；-- 表示之后不是选项。
fi # 结束默认数据设置。
for number in "$@"; do # "$@" 保留每个参数的边界，逐个遍历。
    if [[ ! $number =~ ^-?(0|[1-9][0-9]{0,8})$ ]]; then # 检查每个值是否符合整数约定。
        echo 'Invalid decimal integer.' >&2 # 非法输入写入标准错误。
        exit 2 # 不对不完整的数据集给出最小值。
    fi # 结束当前参数检查。
done # 所有参数检查完成。
smallest=$1 # 用真实的第一个值初始化，避免 smallest=10000 的上限问题。
for number in "$@"; do # 遍历全部数据，包括首项不会影响结果。
    if [ "$number" -lt "$smallest" ]; then # 将当前值与已找到的最小值比较。
        smallest=$number # 发现更小的值就更新最小值。
    fi # 结束本轮判断。
done # 遍历完成。
printf '%s\n' "$smallest" # 打印最终最小值。
