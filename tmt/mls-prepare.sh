#!/bin/bash
# Install selinux-policy-mls and switch the guest to MLS.
#
# Environment:
#   COPR_REPO  optional, owner/project to take selinux-policy from
#              (temporary, for testing policy changes not in Fedora yet)
#   MLS_MODE   permissive (default) or enforcing
#
# Reboot 0: install and switch to MLS permissive; the first MLS boot relabels.
# Reboot 1: for MLS_MODE=enforcing set enforcing and reboot once more.
set -eu

source "$TMT_TREE/tmt/prepare_for_mls.sh"

case "${TMT_REBOOT_COUNT:-0}" in
0)
    if [ -n "${COPR_REPO:-}" ]; then
        dnf -y install 'dnf-command(copr)'
        dnf -y copr enable "$COPR_REPO"
        # Without this dnf takes the Fedora build, which can have a higher
        # version than the COPR one.
        dnf config-manager setopt "copr:copr.fedorainfracloud.org:${COPR_REPO%%/*}:${COPR_REPO##*/}.priority=1"
    fi
    dnf -y install selinux-policy-mls selinux-policy-devel policycoreutils-python-utils audit
    rpm -q selinux-policy selinux-policy-mls selinux-policy-devel
    # AVCs are checked from here on, not only from the last boot
    date '+%m/%d/%Y %H:%M:%S' > /var/tmp/mls-start
    prepare_for_mls_configure
    tmt-reboot -t 1200
    ;;
1)
    if [ "${MLS_MODE:-permissive}" = enforcing ]; then
        sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
        tmt-reboot -t 1200
    fi
    ;;
esac
