# shellcheck shell=bash
Describe 'Herdr Core'
  It 'provides the pinned Herdr TUI'
    When run command /usr/bin/herdr --version
    The status should be success
    The output should equal 'herdr 0.9.5'
  End

  It 'provides the pinned native client'
    When run command herdr-core --version
    The status should be success
    The output should equal 'hc 0.1.22'
  End

  It 'provides the hc command'
    When run command hc --version
    The status should be success
    The output should equal 'hc 0.1.22'
  End

  It 'provides the native desktop app'
    When run command herdr-app --version
    The status should be success
    The output should equal 'herdr-app 0.1.18'
  End

  It 'provides the desktop launcher and icon'
    The path /usr/share/applications/herdr-app.desktop should be file
    The path /usr/share/icons/hicolor/scalable/apps/herdr-app.svg should be file
  End

  It 'provides an opt-in user startup unit'
    The path /usr/lib/systemd/user/herdr-core-start.service should be file
  End
End
