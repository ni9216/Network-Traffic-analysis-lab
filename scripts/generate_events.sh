#!/usr/bin/env bash
set -euo pipefail
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

auth_log="$BASE_DIR/data/logs/linux/auth.log"
sudo_log="$BASE_DIR/data/logs/linux/sudo.log"
malware_log="$BASE_DIR/data/logs/malware/malware.log"
win_log="$BASE_DIR/data/logs/windows/windows-security.csv"

now() { date +"%b %d %H:%M:%S"; }
iso() { date -u +"%Y-%m-%dT%H:%M:%SZ"; }

append_auth_failure() {
  echo "$(now) ubuntu-server sshd[$RANDOM]: Failed password for invalid user test from 203.0.113.$((RANDOM%255)) port $((30000+RANDOM%20000)) ssh2" >> "$auth_log"
}

append_sudo() {
  user=${1:-alice}
  cmd=${2:-/usr/bin/apt update}
  echo "$(now) ubuntu-server sudo: $user : TTY=pts/$((RANDOM%3)) ; PWD=/home/$user ; USER=root ; COMMAND=$cmd" >> "$sudo_log"
}

append_malware() {
  echo "$(iso) host=ubuntu-server source=clamav signature=EICAR_TEST malware_detected=true path=/tmp/eicar-$(date +%s).com" >> "$malware_log"
}

append_win_fail() {
  echo "$(iso),win-host-01,4625,LAB\\\\user$((RANDOM%10)),logon_failure,failed,An account failed to log on" >> "$win_log"
}

usage() {
  echo "Usage: $0 [burst|loop]" >&2
}

case "${1:-burst}" in
  burst)
    append_auth_failure
    append_sudo alice "/usr/bin/apt update"
    append_malware
    append_win_fail
    ;;
  loop)
    echo "Generating events every 5 seconds. Ctrl+C to stop."
    while true; do
      append_auth_failure
      append_sudo bob "/usr/bin/vim /etc/ssh/sshd_config"
      append_malware
      append_win_fail
      sleep 5
    done
    ;;
  *)
    usage; exit 1;;
esac
