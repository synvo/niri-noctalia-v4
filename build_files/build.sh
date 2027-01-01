#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# this installs a package from fedora repos
#dnf5 install -y tmux
dnf5 install -y alacritty
dnf5 install -y distrobox
dnf5 install -y fish
dnf5 install -y niri
dnf5 install -y noctalia
#dnf5 install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release terra-gpg-keys
dnf5 install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release

CREATED_LINKS=()
mkdir -p /etc/pki/rpm-gpg
for key in /usr/share/pki/rpm-gpg/RPM-GPG-KEY-terra*; do
  target="/etc/pki/rpm-gpg/$(basename "$key")"
  if [[ ! -e "$target" ]]; then
    ln -s "$key" "$target"
    CREATED_LINKS+=("$target")
  fi
done

echo "=== terra-gpg-keys files ==="
rpm -ql terra-gpg-keys || true
echo "=== /etc/pki/rpm-gpg ==="
ls -la /etc/pki/rpm-gpg/ || true
echo "=== terra repo gpgkey lines ==="
grep -rn "gpgkey" /etc/yum.repos.d/ || true
dnf5 install -y noctalia-greeter
dnf5 install -y umbriel

if (( ${#CREATED_LINKS[@]} )); then
  rm -f "${CREATED_LINKS[@]}"
  rmdir --ignore-fail-on-non-empty /etc/pki/rpm-gpg
fi

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

# Install RPM Fusion (Needed when using stock Silverblue)
dnf5 install -y \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"

# Install any RPM Fusion packages here, e.g.:
# dnf5 remove -y ffmpeg-free
# dnf5 install -y ffmpeg --allowerasing
dnf5 swap -y ffmpeg-free ffmpeg --allowerasing

dnf5 clean all

#### Example for enabling a System Unit File

systemctl enable podman.socket
