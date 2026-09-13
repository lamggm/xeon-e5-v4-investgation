# Read-only control audit used before/after each window.
import os,sys,json,time
from pathlib import Path
sys.path.insert(0,"scripts")
from mailbox_get01 import read_host_identity_ucode38
identity=read_host_identity_ucode38()
controls={}
for cpu in (0,2):
 fd=os.open(f"/dev/cpu/{cpu}/msr",os.O_RDONLY|os.O_CLOEXEC)
 try:
  controls[str(cpu)]={}
  for address in (0xce,0x194,0x1ac,0x1ad,0x1ae,0x1a2,0x610,0x606,0x19a):
   b=os.pread(fd,8,address)
   if len(b)!=8:raise RuntimeError("Short read")
   controls[str(cpu)][hex(address)]=hex(int.from_bytes(b,"little"))
 finally:os.close(fd)
settings={str(p):p.read_text().strip() for c in Path("/sys/devices/system/cpu").glob("cpu[0-9]*") for p in (c/"power/energy_perf_bias",c/"cpufreq/scaling_governor",c/"cpufreq/scaling_min_freq",c/"cpufreq/scaling_max_freq")}
throttles={str(p):p.read_text().strip() for c in Path("/sys/devices/system/cpu").glob("cpu[0-9]*") for p in (c/"thermal_throttle").glob("*throttle_count")}
fd=os.open("/sys/bus/pci/devices/0000:00:1f.0/config",os.O_RDONLY|os.O_CLOEXEC)
try:bios=os.pread(fd,1,0xdc).hex()
finally:os.close(fd)
out={"identity":identity,"controls":controls,"settings":settings,"throttles":throttles,"bios_cntl":bios,"time_ns":time.time_ns(),"tainted":Path("/proc/sys/kernel/tainted").read_text().strip()}
path=Path(sys.argv[1])
with path.open("x") as f:json.dump(out,f,indent=2);f.flush();os.fsync(f.fileno())
os.chown(path,int(os.environ["SUDO_UID"]),int(os.environ["SUDO_GID"]))
print(json.dumps({"saved":str(path),"online":Path("/sys/devices/system/cpu/online").read_text().strip(),"controls":controls},indent=2))
