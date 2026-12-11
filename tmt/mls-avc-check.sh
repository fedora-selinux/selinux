#!/bin/bash
# PASS if the guest runs the MLS policy in permissive mode and no AVC or
# SELINUX_ERR was logged since mls-prepare.sh started.
set -eu

[ "$(getenforce)" = Permissive ] || { echo "FAIL: not permissive" >&2; exit 1; }
sestatus | grep -q '^Loaded policy name: *mls$' || { echo "FAIL: policy is not mls" >&2; exit 1; }

# ausearch exit status: 0 = matches found, 1 = none, 2 or more = error.
# No pipe here, so the status is ausearch's own.
start=$(cat /var/tmp/mls-start)
rc=0
ausearch -m avc,user_avc,selinux_err,user_selinux_err -i --input-logs -ts $start || rc=$?
[ "$rc" -eq 1 ] || { echo "FAIL: denials found or ausearch error (rc=$rc)" >&2; exit 1; }
echo PASS
