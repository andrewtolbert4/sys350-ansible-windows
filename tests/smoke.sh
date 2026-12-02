#!/usr/bin/env bash
# tests/smoke.sh <student> vms : prove the Windows guests answer.
# Checks: both VMs running, WinRM 5985 open, win_ping, client joined to the domain.
student="${1:?usage: smoke.sh <student> vms}"
mode="${2:-vms}"
cd "$(dirname "$0")/../ansible" || exit 1
fail=0
pass() { echo "PASS  $*"; }
bad()  { echo "FAIL  $*"; fail=1; }

[ "$mode" = vms ] || { echo "only 'vms' is implemented"; exit 2; }

for vm in "$student-win-srv" "$student-win11"; do
  st=$(virsh -c qemu:///system domstate "$vm" 2>/dev/null)
  [ "$st" = running ] && pass "$vm is running" || bad "$vm state: ${st:-missing}"
done

for host in dc client; do
  ip=$(awk -v h="$host" '$1==h {sub("ansible_host=","",$2); print $2}' inventory.ini)
  timeout 3 bash -c "</dev/tcp/$ip/5985" 2>/dev/null \
    && pass "$host ($ip) WinRM 5985 open" || bad "$host ($ip) WinRM 5985 closed"
  ansible -i inventory.ini "$host" -m ansible.windows.win_ping -o 2>/dev/null | grep -q pong \
    && pass "$host win_ping pong" || bad "$host win_ping failed"
done

dom=$(ansible -i inventory.ini client -m ansible.windows.win_shell \
      -a "(Get-CimInstance Win32_ComputerSystem).Domain" 2>/dev/null | grep -v "rc=" | grep -v "^[[:space:]]*$" | grep -v "rc=" | grep -v "^[[:space:]]*$" | tail -1 | tr -d '\r ')
[ "$dom" = "$student.local" ] && pass "client joined $dom" || bad "client domain: '$dom'"

[ $fail -eq 0 ] && echo "ALL SMOKE TESTS PASSED" || echo "SMOKE TESTS FAILED"
exit $fail
