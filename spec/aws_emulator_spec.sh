# shellcheck shell=bash
Describe 'AWS Emulator'
  It 'provides the pinned emulator from immutable storage'
    The path /usr/lib/aws-emulator/bin/aws-emulator should be executable
    The path /usr/bin/aws-emulator should be executable
    The path /usr/bin/aws-emulator-run should be executable
  End

  It 'reports the pinned version'
    When run command aws-emulator -v
    The status should be success
    The output should include 'Version: 1.0.1016'
  End

  It 'provides AWS CLI v2'
    When run command aws --version
    The status should be success
    The output should include 'aws-cli/2.'
  End

  verify_user_service() (
    runtime=$(mktemp -d)
    trap 'rm -rf "$runtime"' EXIT
    XDG_RUNTIME_DIR="$runtime" systemd-analyze --user verify /usr/lib/systemd/user/aws-emulator.service
  )

  It 'provides a valid user service'
    When call verify_user_service
    The status should be success
    The stderr should equal ''
  End

  It 'disables telemetry in the user service'
    When run command grep -Fx 'ExecStart=/usr/bin/aws-emulator --telemetry off' /usr/lib/systemd/user/aws-emulator.service
    The status should be success
    The output should equal 'ExecStart=/usr/bin/aws-emulator --telemetry off'
  End

  It 'restarts the user service after failures'
    When run command grep -Fx 'Restart=on-failure' /usr/lib/systemd/user/aws-emulator.service
    The status should be success
    The output should equal 'Restart=on-failure'
  End

  smoke_test() (
    set -eu
    export HOME
    HOME=$(mktemp -d)
    export AWS_EMULATOR_PORT
    AWS_EMULATOR_PORT=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()')
    aws-emulator -p "$AWS_EMULATOR_PORT" --telemetry off > "$HOME/log" 2>&1 &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; rm -rf "$HOME"' EXIT
    ready=false
    for _ in $(seq 60); do
      if curl -fsS --cacert "$HOME/.aws/emulator/$AWS_EMULATOR_PORT/ca.pem" "https://127.0.0.1:$AWS_EMULATOR_PORT/__admin/health" >/dev/null 2>&1; then
        ready=true
        break
      fi
      kill -0 "$pid" || { printf 'Emulator exited during startup\n' >&2; return 1; }
      sleep 1
    done
    [ "$ready" = true ] || { printf 'Emulator did not become ready\n' >&2; return 1; }
    aws-emulator-run aws s3api create-bucket --bucket emulator-smoke-test >/dev/null
    aws-emulator-run aws s3api list-buckets --query 'Buckets[].Name' --output text
  )

  It 'serves signed S3 requests using generated credentials and TLS'
    When call smoke_test
    The status should be success
    The output should equal 'emulator-smoke-test'
  End
End
