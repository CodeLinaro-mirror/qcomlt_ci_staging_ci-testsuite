#!/bin/sh

source /usr/lib/ci-testsuite/utils/helpers.sh

if ! [ -e /kselftest/run_kselftest.sh ]; then
	testsuite_report_test_skipped $1
	exit 0
fi

if ! [ -e /kselftest/kselftest-list.txt ]; then
	testsuite_report_test_skipped $1
	exit 0
fi

# This test must be enabled in ci_testsuite_allow kernel params
if ! testsuite_check_allow $1; then
	exit 0
fi

# Fix ld.so path
[ -e /lib/ld-linux-aarch64.so.1 ] || ln -s /usr/lib/ld-linux-aarch64.so.1 /lib/

testsuite_report_start_case $1

while read test; do
    testsuite_report_start_case "$1-$test"

    (cd /kselftest/; ./run_kselftest.sh -s -t $test > /tmp/log 2>&1)

    cat /kselftest/output.log

    testsuite_report_end_case "$1-$test"

    grep -c "not ok" /tmp/log > /dev/null
    if [ $? -lt 1 ]; then
        grep -c "exit=127" /tmp/log  > /dev/null
        if [ $? -lt 1 ]; then
            testsuite_report_test_skipped "$1-$test"
        else
            testsuite_report_test_failure "$1-$test"
        fi
    else
        grep -c "SKIP" /tmp/log > /dev/null
        if [ $? -lt 1 ]; then
            testsuite_report_test_skipped "$1-$test"
        else
            testsuite_report_test_pass "$1-$test"
        fi
    fi
done < /kselftest/kselftest-list.txt

testsuite_report_end_case_pass $1

exit 0
