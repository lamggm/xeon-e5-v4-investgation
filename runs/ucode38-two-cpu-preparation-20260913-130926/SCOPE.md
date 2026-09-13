# Authorized two-CPU microcode38 window

The user explicitly selected “Sim, executar essa janela agora” after disclosure of a maximum 60-second window with only CPUs0/2 online, one worker, 30x/35x/36x, full CPU/policy restoration, and hard-hang risk. No voltage, BCLK, firmware/flash or additional mailbox operation is authorized by this window.

Read-only preflight observed 28 online CPUs on microcode0xb000038, maximum coretemp45C, and no stranded userspace affinities/cpusets. Repeat preflight inside the controller immediately before mutation. Refuse concurrent builds/experiments; do not stop unrelated work.

Prepared existing controller/wrapper were read and reviewed; source and worker hashes passed the wrapper gate. All104 existing/new unit checks passed in separate system-Python interpreters. Two additional clearly synthetic tests exercised execute_live, the actual hotplug context with a fake backend, real ratio transaction with fake MSRs, cleanup ordering and full audit on success and workload abort. No hardware writes occurred during these validations.

Execution must use committed, hash-matching files. One authorized matrix only; no automatic retry after an uncertain submission or hardware-write failure. The wrapper must capture kernel records and final CPU/microcode state; follow with an independent read-only control audit.
