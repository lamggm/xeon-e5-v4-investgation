#!/usr/bin/bash
set -uo pipefail
umask 077

repo=/home/lamggm/Projects/xeon-unlock-investigation
cd "$repo" || exit 2

hash_gate() {
  /usr/bin/sha256sum -c - <<'HASHES'
4c283c633ada998644e68270c0f12f4d496578acd3d980378dd673042e9bb406  scripts/ucode38_two_cpu_probe.py
c26a0633add9f98e9bfb58caccbf1677db62b358955b759d7967c930c675ae20  scripts/controlled_turbo.py
7597dcf9016aeb670ae5180d3484d17dba3062c857a22aed428bcba1fe6cd961  scripts/ucode38_ratio_probe.py
4025d8d3c2563d719032b5215d25fe1b9d1754fdf9332cb8c0ca255baf326867  scripts/diagnostic_probe.py
f46cb78adf369d846d483f0c4ff7a7d966b1cb70d1b51e4aa19b771d5124c8c1  scripts/mailbox_get01.py
dbadaa9642afd30167b8badb6e8b084603dbd4dce692ea6f7156fd15a629e6f2  scripts/verified_worker
15130d91bbf529a2705457eac5009b43f8473dd1f44023d7e07c61c6b743a246  scripts/verified_worker.c
HASHES
}

validate() {
  hash_gate || return 2
  /usr/bin/python -B scripts/checks_ucode38_two_cpu.py || return 2
  /usr/bin/python -B scripts/checks_ucode38_ratio.py || return 2
  /usr/bin/python -B scripts/checks_controlled_safety.py || return 2
  /usr/bin/python -B scripts/ucode38_two_cpu_probe.py --dry-run >/dev/null || return 2
}

if [[ ${1-} == --validate-only ]]; then
  validate
  exit $?
fi
if (($#)); then
  printf 'No arguments accepted (except --validate-only)\n' >&2
  exit 2
fi
if ((EUID != 0)); then
  printf 'Run this exact wrapper through sudo from the authorized SSH TTY.\n' >&2
  exit 2
fi

validate || exit $?
run_dir=$(/usr/bin/mktemp -d runs/ucode38-two-cpu-XXXXXXXX) || exit 2
journal="$run_dir/live.jsonl"
start_epoch=$(/usr/bin/date +%s)

printf 'RUN_DIR=%s\n' "$repo/$run_dir"
/usr/bin/python -B scripts/ucode38_two_cpu_probe.py \
  --execute --authorized-hotplug --journal "$journal" \
  > >(/usr/bin/tee "$run_dir/controller.stdout.log") \
  2> >(/usr/bin/tee "$run_dir/controller.stderr.log" >&2)
controller_rc=$?

/usr/bin/journalctl -k --since "@$start_epoch" --no-pager \
  >"$run_dir/kernel-window.log" 2>"$run_dir/kernel-window.stderr.log"
kernel_rc=$?

RUN_DIR="$run_dir" CONTROLLER_RC="$controller_rc" KERNEL_RC="$kernel_rc" \
/usr/bin/python -B - <<'PY'
import json, os
from pathlib import Path
run = Path(os.environ['RUN_DIR'])
errors = []
events = []
try:
    events = [json.loads(line) for line in (run/'live.jsonl').read_text().splitlines()]
except Exception as exc:
    errors.append(f'journal read: {exc!r}')
final = [event for event in events if event.get('event') == 'final_audit']
exit_events = [event for event in events if event.get('event') == 'exit']
controller = int(os.environ['CONTROLLER_RC'])
kernel_rc = int(os.environ['KERNEL_RC'])
if kernel_rc != 0:
    errors.append(f'kernel journal capture failed with status {kernel_rc}')
if controller == 0:
    if len(final) != 1 or final[0].get('passed') is not True:
        errors.append('controller returned0 without one passing final_audit')
    if len(exit_events) != 1 or exit_events[0].get('status') != 0:
        errors.append('controller returned0 without durable exit status0')
online = Path('/sys/devices/system/cpu/online').read_text().strip()
if online != '0-27':
    errors.append(f'post-wrapper online mask is {online!r}, expected 0-27')
microcodes = sorted({line.split(':',1)[1].strip() for line in Path('/proc/cpuinfo').read_text().splitlines()
                     if line.startswith('microcode')})
if microcodes != ['0xb000038']:
    errors.append(f'post-wrapper microcodes changed: {microcodes!r}')
kernel_text = (run/'kernel-window.log').read_text(errors='replace') if (run/'kernel-window.log').exists() else ''
notable = [line for line in kernel_text.splitlines() if any(word in line.lower() for word in
           ('mce', 'machine check', 'hardware error', 'thermal', 'throttl', 'out_of_spec', 'unrecognized msr'))]
summary = {
    'controller_rc': controller,
    'kernel_capture_rc': int(os.environ['KERNEL_RC']),
    'journal_events': len(events),
    'final_audit': final[-1] if final else None,
    'durable_exit': exit_events[-1] if exit_events else None,
    'post_online': online,
    'post_microcodes': microcodes,
    'kernel_notable_lines': notable,
    'wrapper_audit_errors': errors,
}
(run/'wrapper-summary.json').write_text(json.dumps(summary, indent=2, sort_keys=True)+'\n')
print(json.dumps(summary, indent=2, sort_keys=True))
raise SystemExit(3 if errors else controller)
PY
audit_rc=$?

if [[ -n ${SUDO_UID-} && -n ${SUDO_GID-} ]]; then
  /usr/bin/chown -R "$SUDO_UID:$SUDO_GID" "$run_dir" || audit_rc=3
fi
exit "$audit_rc"
