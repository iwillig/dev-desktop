# shellcheck shell=bash
Describe 'Logseq DB desktop and CLI'
  It 'includes the extracted desktop AppImage entry point'
    When run test -x /usr/lib/logseq-desktop/AppRun
    The status should be success
  End

  It 'provides a desktop launcher'
    When run grep -q '^Exec=/usr/lib/logseq-desktop/AppRun %U$' /usr/share/applications/logseq.desktop
    The status should be success
  End

  It 'provides the official npm CLI'
    When run sh -c 'logseq --version | grep -q "0.4.3"'
    The status should be success
  End
End
