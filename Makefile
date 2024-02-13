install:
	install -d ${SYSTEMD_PREFIX}
	install -m 0644 testsuite.service ${SYSTEMD_PREFIX}/

	install -d ${PREFIX}/bin
	install -m 0755 testsuite.sh ${PREFIX}/bin/

	install -d ${PREFIX}/lib/testsuite/
	install -d ${PREFIX}/lib/testsuite/utils
	install -d ${PREFIX}/lib/testsuite/tests

	install -m 0755 ${WORKDIR}/utils/helpers.sh ${PREFIX}/lib/testsuite/utils/

	install -m 0755 tests/0000-smoke.sh ${PREFIX}/lib/testsuite/tests/
	install -m 0755 tests/0001-bootrr.sh ${PREFIX}/lib/testsuite/tests/
	install -m 0755 tests/0002-mybw.sh ${PREFIX}/lib/testsuite/tests/

