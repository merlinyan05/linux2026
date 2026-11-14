#!/bin/bash
# 输入范围为带可选负号、无多余前导零、至多九位的十进制整数。
printf 'Enter the first integer:\n' # 提示输入第一个整数。
IFS= read -r first || exit 2 # 读取整行，保留反斜杠；输入结束时退出。
printf 'Enter the second integer:\n' # 提示输入第二个整数。
IFS= read -r second || exit 2 # 第二个值保存在大小写敏感的 second 变量中。
pattern='^-?(0|[1-9][0-9]{0,8})$' # 限制格式和范围，避免八进制解释及算术溢出。
if [[ ! $first =~ $pattern || ! $second =~ $pattern ]]; then # 任意一个输入非法就拒绝。
    echo 'Enter decimal integers with at most 9 digits and no leading zeros.' >&2 # 给出输入约定。
    exit 2 # 输入错误不进入比较分支。
fi # 结束检查。
if [ "$first" -gt "$second" ]; then # -gt 表示整数大于；方括号两侧必须留空格。
    printf '%s is greater than %s\n' "$first" "$second" # 输出大于关系。
elif [ "$first" -lt "$second" ]; then # -lt 表示整数小于。
    printf '%s is less than %s\n' "$first" "$second" # 使用 first，修正课件中的 FIRST。
else # 不大于也不小于时，两数相等。
    printf '%s is equal to %s\n' "$first" "$second" # 输出等于关系。
fi # 结束 if/elif/else 结构。
