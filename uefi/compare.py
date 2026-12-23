"""Compare the current GRUB handoff with the first Linux snapshot, offline."""
from pathlib import Path
from datetime import datetime, timezone
import json
import re
import sys

REGS = (0x8b, 0xce, 0x194, 0x199, 0x1ac, 0x1ad, 0x1ae, 0x606, 0x610,
        0x648, 0x649, 0x64b, 0x64c, 0x690)


def parse(blob):
    if len(blob) != 1024:
        raise ValueError("tamanho inválido")
    lines = blob.decode('ascii').rstrip().splitlines()
    if lines[:1] != ['XD4-UEFI-1'] or lines[-1:] != ['end=1']:
        raise ValueError("registro incompleto")
    data = dict(s.split('=', 1) for s in lines[1:-1])
    keys = {'scope', 'cpuid', 'apic', 'hypervisor'}
    if 'rtc' in data:
        keys.add('rtc')
        if not re.fullmatch(r'\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d', data['rtc']):
            raise ValueError("RTC inválido")
    if data['scope'] == 'E5-2680_v4_BSP':
        if data['cpuid'] != '0x406f1' or data['hypervisor'] != '0':
            raise ValueError("plataforma inesperada")
        keys.update(map(hex, REGS))
        for reg in REGS:
            if not re.fullmatch(r'0x[0-9a-f]{16}', data[hex(reg)]):
                raise ValueError("MSR inválido")
    elif data['scope'] != 'CPUID_only':
        raise ValueError("escopo desconhecido")
    if set(data) != keys or len(data) != len(lines)-2 or not re.fullmatch(
            r'0x[0-9a-f]{1,8}', data['cpuid']) or not re.fullmatch(
            r'\d{1,3}', data['apic']) or data['hypervisor'] not in ('0','1'):
        raise ValueError("campos desconhecidos")
    return data


def compare(d, linux, rev):
    print("UEFI gravado | CPUID", d['cpuid'], "| APIC", d['apic'], "| RTC", d.get('rtc','?'))
    if d['scope'] != 'E5-2680_v4_BSP':
        print("Somente CPUID. Plataforma diferente ou virtualizada. Nenhum MSR lido no UEFI.")
        return
    hint = int(d['0x8b'], 16) >> 32
    print("Microcódigo UEFI (indicação passiva)", hex(hint) if hint else '?', "| Linux", rev)
    print("MSR     UEFI (BSP)         Linux (CPU 0)      comparação")
    for reg in REGS[1:]:
        key = hex(reg)
        old = int(d[key], 16)
        value = linux.get(key)
        if isinstance(value, str) and re.fullmatch('0x[0-9a-fA-F]{1,16}', value):
            new = int(value, 16)
            status = 'igual' if new == old else 'diferente'
            print(f'{key:7} {old:#018x} {new:#018x} {status}')
        else:
            print(f'{key:7} {old:#018x} indisponível')
    print("0x199 é uma solicitação. 0x690 inclui histórico. Diferenças não provam causalidade.")


def check_time(rtc, seconds, uptime):
    # Compare the same hardware clock, independent of the Linux timezone.
    captured = datetime.fromisoformat(rtc).replace(tzinfo=timezone.utc).timestamp()
    delta = seconds - uptime - captured
    if not -5 <= delta <= 300:
        raise ValueError("RTC incompatível com o início do kernel")
    return round(delta)


def main(media):
    if 'xd4_preboot=attempt' not in Path('/proc/cmdline').read_text().split():
        print("Etapa UEFI ausente neste boot. Registro anterior ignorado.")
        return
    with (media/'XEONLAB/PREBOOT.TXT').open('rb') as f:
        blob = f.read(1025)
    d = parse(blob)
    seconds = int(Path('/sys/class/rtc/rtc0/since_epoch').read_text())
    uptime = float(Path('/proc/uptime').read_text().split()[0])
    gap = check_time(d['rtc'], seconds, uptime)
    # Refuse a record already archived by an earlier boot, even after a rapid reboot.
    for prev in (media/'XEONLAB/RESULTADOS').glob('*/uefi.txt'):
        with prev.open('rb') as f:
            if f.read(1025) == blob:
                other = prev.with_name('boot-id.txt')
                if not other.exists() or other.read_bytes() != Path('boot-id.txt').read_bytes():
                    raise ValueError('registro já usado em outro boot')
    Path('uefi.txt').write_bytes(blob)
    print("Intervalo estimado entre UEFI e kernel", gap, "s")
    linux = {}
    if Path('measurements.jsonl').exists():
        with open('measurements.jsonl') as f:
            linux = json.loads(next(f, '{}')).get('msr', {})
    rev = re.search(r'microcode\s*:\s*(0x[0-9a-fA-F]+)', Path('cpu.txt').read_text())
    compare(d, linux, rev.group(1) if rev else '?')


if __name__ == '__main__':
    try:
        main(Path(sys.argv[1]))
    except (OSError, ValueError, KeyError, TypeError) as e:
        print("Comparação indisponível", e)
        sys.exit(1)
