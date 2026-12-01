# shellcheck shell=bash
Describe 'Zoom desktop client'
  It 'has the official RPM installed'
    When run command rpm -q zoom
    The status should be success
    The output should include 'zoom-'
  End

  It 'keeps the client in the image'
    The path /usr/lib/zoom/zoom should be executable
  End

  It 'provides a desktop launcher'
    The path /usr/share/applications/Zoom.desktop should be file
  End

  It 'recreates its /opt compatibility link at boot'
    When run command grep -Fx 'L /var/opt/zoom - - - - /usr/lib/zoom' /usr/lib/tmpfiles.d/zoom.conf
    The status should be success
    The output should equal 'L /var/opt/zoom - - - - /usr/lib/zoom'
  End
End
