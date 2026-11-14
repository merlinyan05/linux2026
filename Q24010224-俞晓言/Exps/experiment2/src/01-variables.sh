#!/bin/bash
# 使用 Bash 解释器；普通 Shell 变量与函数内的 local 变量不是同一个概念。
unset var1 var2 # 清除可能继承的同名变量，避免影响实验。
var1="welcome to use local variable" # 赋值时等号两侧不能有空格。
var2="I am global varible" # 保留课件原字符串；此时仍只是当前 Shell 的变量。
export var2 # 将 var2 标记为环境变量，使后续子进程能继承它。
printf 'Child bash:\n' # 标出下面的输出来自新启动的子 Bash。
bash -c 'printf "var1=<%s>\nvar2=<%s>\n" "$var1" "$var2"' # 单引号延迟展开，由子 Bash 读取变量。
printf 'Parent bash:\n' # 子 Bash 结束后，当前脚本继续运行。
printf 'var1=<%s>\nvar2=<%s>\n' "$var1" "$var2" # 当前 Shell 中两个变量都仍然存在。
