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

testsuite_report_start_case $1

while read test; do
    testsuite_report_start_case "$1-$test"

    pushd /kselftest/
    ./run_kselftest.sh -s -t $test > /tmp/log 2>&1
    popd

    cat /kselftest/output.log

    testsuite_report_end_case "$1-$test"

    if grep -c "not ok" /tmp/log > /dev/null; then
        if grep -c "exit=127" /tmp/log; then
            testsuite_report_test_skipped "$1-$test"
        else
            testsuite_report_test_failure "$1-$test"
        fi
    else
        if grep -c "SKIP" /tmp/log > /dev/null; then
            testsuite_report_test_skipped "$1-$test"
        else
            testsuite_report_test_pass "$1-$test"
        fi
    fi
done < /kselftest/kselftest-list.txt

testsuite_report_end_case_pass $1

exit 0
