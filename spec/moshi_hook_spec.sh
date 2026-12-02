# shellcheck shell=bash
Describe 'Moshi Hook'
  It 'provides the pinned companion daemon'
    When run command moshi-hook --version
    The status should be success
    The output should equal 'moshi-hook version 0.4.71'
  End

  It 'provides the moshi alias'
    When run command moshi --version
    The status should be success
    The output should equal 'moshi-hook version 0.4.71'
  End
End
