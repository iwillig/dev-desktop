# shellcheck shell=bash
Describe 'ngrok'
  It 'installs the agent in the image'
    The path /usr/bin/ngrok should be executable
  End

  It 'provides the pinned Linux agent'
    When run /usr/bin/ngrok version
    The status should be success
    The output should equal 'ngrok version 3.39.13'
  End
End
