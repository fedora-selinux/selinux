# Switch the guest from targeted to the SELinux MLS policy.
#
# Follows "Switching the SELinux policy to MLS" in the RHEL "Using SELinux"
# guide: permissive + SELINUXTYPE=mls, fixfiles -F onboot, reboot. The
# relabel then happens in selinux-autorelabel.service during the reboot.
#
# One addition to the documented steps: the MLS policy has no unconfined
# user, so map root to sysadm_u and allow ssh_sysadm_login. Without this
# Testing Farm cannot log in over ssh after the switch.

prepare_for_mls_configure() {
    sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
    sed -i 's/^SELINUXTYPE=.*/SELINUXTYPE=mls/' /etc/selinux/config
    # -N: do not reload, the running policy stays targeted until reboot
    semanage login -N -m -s sysadm_u root
    semanage boolean -N -m --on ssh_sysadm_login
    fixfiles -F onboot
}
