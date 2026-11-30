# shellcheck shell=bash
Describe 'Default shell'
  It 'is set to fish for new users'
    When run grep '^SHELL=/usr/bin/fish' /etc/default/useradd
    The status should be success
    The output should include '/usr/bin/fish'
  End
End

Describe 'SELinux boot configuration'
  It 'requests SELinux be disabled at boot'
    When run grep -F 'kargs = ["selinux=0"]' /usr/lib/bootc/kargs.d/90-disable-selinux.toml
    The status should be success
    The output should include 'selinux=0'
  End
End

Describe 'Homebrew'
  It 'is cloned to /var/home/linuxbrew/.linuxbrew'
    When run sh -c '[ -d /var/home/linuxbrew/.linuxbrew ]'
    The status should be success
  End

  It 'is owned by the wheel group'
    When run sh -c 'stat -c "%G" /var/home/linuxbrew/.linuxbrew | grep -q wheel'
    The status should be success
  End
End

Describe 'Homebrew TLS trust'
  It 'provides the Homebrew ca-certificates bundle'
    When run sh -c 'test -s /home/linuxbrew/.linuxbrew/opt/ca-certificates/share/ca-certificates/cacert.pem'
    The status should be success
  End

  It 'points Homebrew OpenSSL to Fedora trust without global library overrides'
    When run sh -c 'test -L /home/linuxbrew/.linuxbrew/etc/openssl@4/cert.pem && test -s /home/linuxbrew/.linuxbrew/etc/openssl@4/cert.pem && readlink /home/linuxbrew/.linuxbrew/etc/openssl@4/cert.pem | grep -Fxq /etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem'
    The status should be success
  End
End

Describe 'SDKMAN'
  It 'is installed to /var/sdkman'
    When run sh -c '[ -d /var/sdkman ]'
    The status should be success
  End

  It 'has the sdkman-init script'
    When run sh -c '[ -f /var/sdkman/bin/sdkman-init.sh ]'
    The status should be success
  End

  It 'has fish integration at /etc/fish/functions/sdk.fish'
    When run sh -c '[ -f /etc/fish/functions/sdk.fish ]'
    The status should be success
  End
End

Describe 'Node toolchain'
  It 'provides Node 24 and Corepack-managed pnpm shims'
    When run sh -c 'node --version | grep -E "^v24\\." && corepack --version && test -L /usr/bin/pnpm && test -L /usr/bin/pnpx'
    The status should be success
    The output should include 'v24.'
  End

  It 'provides Docker and the Compose plugin'
    When run sh -c 'docker --version && docker compose version'
    The status should be success
    The output should include 'Docker Compose'
  End
End

Describe 'Node version managers'
  It 'loads upstream nvm with a user-owned version directory'
    # shellcheck disable=SC2016
    When run bash -c 'export HOME=/tmp/nvm-spec-home; unset NVM_DIR; . /etc/profile.d/nvm.sh; test "$NVM_DIR" = "$HOME/.nvm" && nvm --version'
    The status should be success
    The output should include '0.40.8'
  End

  It 'provides the fish native nvm function'
    When run fish -c 'functions -q nvm; and nvm --version'
    The status should be success
    The output should be present
  End
End

Describe 'Nyxt'
  It 'has its AppImage directory at /usr/lib/nyxt'
    When run sh -c '[ -d /usr/lib/nyxt ]'
    The status should be success
  End

  It 'is accessible from PATH via /usr/bin/nyxt symlink'
    When run sh -c '[ -L /usr/bin/nyxt ]'
    The status should be success
  End
End

Describe 'Systemd services'
  It '1Password installer service is enabled in multi-user.target'
    When run sh -c '[ -L /etc/systemd/system/multi-user.target.wants/install-1password.service ]'
    The status should be success
  End

  It 'Pi coding agent installer is a global user unit enabled in default.target'
    When run sh -c '[ -L /etc/systemd/user/default.target.wants/pi-coding-agent-install.service ]'
    The status should be success
  End

  It 'Pi coding agent installer pins PATH so it installs into ~/.local/bin, not ~/.pi/agent/bin'
    When run grep -q '^Environment=PATH=%h/.local/bin:' /etc/systemd/user/pi-coding-agent-install.service
    The status should be success
  End
End

Describe 'npm global tools'
  It 'are installed under /usr (not ~/.npm)'
    When run sh -c '[ -f /usr/bin/tsc ]'
    The status should be success
  End
End
