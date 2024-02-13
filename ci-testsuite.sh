#!/bin/sh

source /usr/lib/ci-testsuite/utils/helpers.sh

exec >> /dev/kmsg

# sleep for the default driver_deferred_probe_timeout delay
sleep 10

TESTS=`ls /usr/lib/ci-testsuite/tests/`

if [ -n "$TESTS" ]; then
	testsuite_report_start_case testsuite-loop
	START_TIME=`date +"%s"`
	for testscript in $TESTS; do
		TESTNAME=`basename $testscript .sh`
		/usr/lib/ci-testsuite/tests/$testscript $TESTNAME
		if [ $? -gt 0 ]; then
			testsuite_report_test_failure $TESTNAME
		fi
	done
	END_TIME=`date +"%s"`
	testsuite_report_end_case testsuite-loop
	testsuite_report_test_data testsuite-loop `expr $END_TIME - $START_TIME` "seconds"
else
	testsuite_report_test_skipped testsuite-loop
fi

sleep 1

# Terminates CDBA
echo "Requesting Power Off"
sleep 1
echo "~~~~~~~~~~~~~~~~~~~~";
sleep 1
echo "~~~~~~~~~~~~~~~~~~~~";
