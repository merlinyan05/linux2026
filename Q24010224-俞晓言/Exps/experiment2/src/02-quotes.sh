#!/bin/bash
# 在包含测试文件的目录运行，观察通配符、引号和命令替换。
export LC_ALL=C # 固定文件名排序，便于重复验证结果。
printf 'echo * => '; echo * # 未加引号的星号展开为当前目录的非隐藏文件名。
printf 'echo "*" => '; echo "*" # 双引号抑制通配符展开，输出字面星号。
var3="*" # 把一个星号字符存入变量；赋值时不会展开为文件列表。
printf 'echo $var3 => '; echo $var3 # 故意不加引号，演示变量展开后的路径名展开。
printf 'echo "$var3" => '; echo "$var3" # 双引号允许变量展开，但不进行路径名展开。
printf "echo '\$var3' => "; echo '$var3' # 单引号保留变量名本身，输出 $var3。
var4=`ls -l` # 反引号执行命令并捕获标准输出，去掉末尾换行。
printf 'var4 (ls -l):\n%s\n' "$var4" # 双引号保留命令输出中的空格和内部换行。
var5=ls # 这里存储的是命令名字符串，并没有执行 ls。
printf 'command stored in var5:\n'; echo "`$var5`" # 在命令替换中执行变量保存的命令。
printf 'Modern substitution:\n%s\n' "$(ls)" # 等价演示现代的 $(...) 命令替换语法。
