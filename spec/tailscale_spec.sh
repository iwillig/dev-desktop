# shellcheck shell=bash
Describe 'Tailscale (provided by Bluefin)'
  It 'has the Tailscale package and client'
    When run command rpm -q tailscale
    The status should be success
    The output should include 'tailscale-'
  End

  It 'provides the client and daemon'
    The path /usr/sbin/tailscale should be executable
    The path /usr/sbin/tailscaled should be executable
  End

  It 'enables tailscaled at boot'
    When run command systemctl is-enabled tailscaled.service
    The status should be success
    The output should include 'enabled'
  End
End
