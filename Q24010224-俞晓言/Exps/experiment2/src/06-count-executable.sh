#!/bin/bash
# 统计当前目录中的可执行普通文件，包含隐藏文件，不递归进入子目录。
shopt -s nullglob dotglob # 无匹配时得到空列表；dotglob 让 * 包含隐藏名称。
count=0 # 从零开始计数。
for file in *; do # 对当前目录中每个名称循环；展开结果作为完整参数保留。
    if [[ -f $file && -x $file ]]; then # -f 确认普通文件，-x 确认当前用户具有执行权限。
        count=$((count + 1)) # 算术展开完成整数加法，无需调用外部 expr。
    fi # 目录只有搜索权限也不会被统计。
done # 遍历结束。
printf 'Total of %d files executable\n' "$count" # 输出数量；指向普通文件的符号链接按目标判断。
