# shellcheck shell=sh
# The nvm implementation is image-owned; Node versions are user-owned.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ -s /usr/lib/nvm/nvm.sh ]; then
    # shellcheck disable=SC1091
    . /usr/lib/nvm/nvm.sh
fi
