#!/usr/bin/env bash
# 按编号在独立的临时目录里构建并验证运行结果。
set -eu
set -o pipefail
source_dir=$(cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT
cp -R -- "$source_dir/src" "$source_dir/Makefile" "$work/"
cd "$work"
export LC_ALL=C

run() {
    printf '$'
    printf ' %q' "$@"
    printf '\n'
    "$@"
}

section=${1:-all}
printf 'Q24010224 俞晓言 - Experiment 3 / %s\n' "$section"
case "$section" in
    build)
        run make build/show_text.o build/list_directory.o build/change_directory.o
        run ls build
        for program in show_text list_directory change_directory; do
            test ! -e "$program"
        done
        run make
        run ls -1 show_text list_directory change_directory
        run make clean
        test -z "$(ls -A build)"
        for program in show_text list_directory change_directory; do
            test -x "$program"
        done
        printf 'PASS: object files removed; executables retained.\n'
        ;;
    text)
        make -s show_text
        printf 'Linux programming\nSecond line\nLast line without newline' > 'sample text.txt'
        run ./show_text 'sample text.txt'
        printf '\n'
        ./show_text 'sample text.txt' > displayed.txt
        cmp -- 'sample text.txt' displayed.txt
        if run ./show_text missing.txt 2>&1; then exit 1; fi
        printf 'PASS: exact content matched; missing file rejected.\n'
        ;;
    list)
        make -s list_directory
        mkdir -p listing/subdir listing/empty
        touch listing/.hidden 'listing/two words.txt' listing/alpha.txt
        cd listing
        run ../list_directory
        diff -u <(printf '%s\n' .hidden alpha.txt empty subdir 'two words.txt') <(../list_directory | sort)
        cd empty
        run ../../list_directory
        test -z "$(../../list_directory)"
        printf 'PASS: exact names matched; empty directory yielded no names.\n'
        ;;
    cwd)
        make -s change_directory
        mkdir 'target dir'
        initial=$(pwd -P)
        run pwd -P
        run ./change_directory 'target dir'
        run pwd -P
        actual=$(./change_directory 'target dir')
        test "$actual" = "$(printf 'Before: %s\nAfter:  %s/target dir' "$initial" "$initial")"
        test "$(pwd -P)" = "$initial"
        if run ./change_directory missing-dir 2>&1; then exit 1; fi
        if ./change_directory Makefile > /dev/null 2>&1; then exit 1; fi
        printf 'PASS: child changed directory; parent stayed; invalid targets rejected.\n'
        ;;
    all)
        for test_case in build text list cwd; do
            bash "$source_dir/run_demo.sh" "$test_case"
        done
        printf '\nPASS: all four checks completed.\n'
        ;;
    *) printf 'Usage: %s [build|text|list|cwd|all]\n' "$0" >&2; exit 2 ;;
esac
