# shellcheck shell=bash
Describe 'Desktop health dashboard'
  It 'installs an executable dashboard'
    The path /usr/bin/desktop-health should be executable
  End

  It 'prints a snapshot without requiring hardware sensors'
    When run /usr/bin/desktop-health --once
    The status should be success
    The output should include 'DESKTOP HEALTH'
    The output should include 'Temperature status'
    The output should include 'Hardware sensors'
    The output should include 'not total wall power'
  End

  It 'warns when temperatures cross dashboard thresholds'
    # shellcheck disable=SC2016
    When run sh -c 'd=$(mktemp -d) || exit 1; trap '\''rm -rf "$d"'\'' EXIT; printf "#!/bin/sh\nprintf '\''k10temp-pci-00c3\\nTctl: +91.0C\\namdgpu-pci-0400\\nedge: +86.0C\\nnvme-pci-0300\\nComposite: +71.0C\\n'\''\n" > "$d/sensors"; chmod +x "$d/sensors"; PATH="$d:$PATH" /usr/bin/desktop-health --once'
    The status should be success
    The output should include 'CPU Tctl: HIGH'
    The output should include 'GPU edge: WARM'
    The output should include 'SSD composite: WARM'
  End
End
