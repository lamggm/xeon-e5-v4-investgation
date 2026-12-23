"""Análise offline dos oito blocos de TSC/HPET e TSC/ACPI PM. Python 3 e libfftw3."""

import ctypes as C, math, statistics, struct, sys, gzip, csv
from math import pi, sin, cos, hypot

lib = C.CDLL("libfftw3.so.3")
ptr = C.c_void_p
lib.fftw_plan_dft_r2c_1d.restype = ptr
lib.fftw_plan_dft_r2c_1d.argtypes = [C.c_int, ptr, ptr, C.c_uint]
lib.fftw_execute.argtypes = [ptr]
lib.fftw_execute.restype = None
lib.fftw_destroy_plan.argtypes = [ptr]
N = 262144
step = 1 / 1000000
df = 1 / (N * step)
x = (C.c_double * N)()
y = (C.c_double * (N + 2))()
plan = lib.fftw_plan_dft_r2c_1d(N, x, y, 64)
tsc = 2394455400.0


def spectrum(d, ref):
    raw = [(a + dt * 0.5, c, dt) for a, c, dt in d]
    med = statistics.median(dt for a, c, dt in raw)
    # Rejeitar latências muito altas. Ajustar a reta para o resíduo de fase.
    raw = [(a, c, dt) for a, c, dt in raw if abs(dt - med) < 128]
    h = sum(c for a, c, dt in raw) / len(raw)
    t = sum(a for a, c, dt in raw) / len(raw)
    ratio = sum((c - h) * (a - t) for a, c, dt in raw) / sum(
        (c - h) ** 2 for a, c, dt in raw
    )
    span = raw[-1][0]
    vals = [
        (
            a / tsc,
            (a - t) - (c - h) * ratio,
            dt - med,
            0.5 - 0.5 * cos(2 * pi * a / span),
        )
        for a, c, dt in raw
    ]
    wsum = sum(w for a, e, l, w in vals)
    C.memset(x, 0, N * 8)
    for a, e, l, w in vals:
        x[round(a / step)] += e * w
    lib.fftw_execute(plan)

    def amp(k):
        return hypot(y[k * 2], y[k * 2 + 1]) * 2 / wsum

    def peak(lo, hi):
        k = max(range(math.ceil(lo / df), math.floor(hi / df)), key=amp)
        p, q, r = amp(k - 1), amp(k), amp(k + 1)
        return df * (k + 0.5 * (p - r) / (p - 2 * q + r))

    f = peak(30000, 33000)
    alt = peak(8000, 105000)
    bg = statistics.median(
        amp(k) for k in range(int(20000 / df), int(45000 / df)) if abs(k * df - f) > 150
    )

    # Projeção no tempo original sem aproximação à grade da FFT.
    def project(fr, pos=1):
        s = c = 0.0
        for v in vals:
            p = 2 * pi * fr * v[0]
            m = v[pos] * v[3]
            s += m * sin(p)
            c += m * cos(p)
        return complex(c, s) * (2 / wsum)

    pr = project(f)
    dl = project(f, 2)
    # Se a variação de frequência for triangular, converter o fundamental da fase em faixa pico a pico.
    pct = abs(pr) * 2 * pi * f / tsc * pi**2 / 4 * 100
    return [
        len(raw),
        round(ref * ratio / 24e6, 5),
        round(f, 2),
        round(abs(pr), 3),
        round(bg, 3),
        round(abs(pr) / bg, 1),
        round(abs(dl), 3),
        round(abs(project(3 * f)), 3),
        round(pct, 4),
        round(alt, 2),
        round(abs(project(alt)), 3),
    ]


out = csv.writer(sys.stdout, lineterminator="\n")
out.writerow(
    "serie,ref,pausas,n,bclk_indireto_mhz,pico_hz,fundamental_ciclos,mediana_banda_ciclos,fator,latencia_fund_ciclos,terceiro_ciclos,triangular_pp_pct,pico_amplo_hz,amp_amplo_ciclos".split(
        ","
    )
)
with (gzip.open if sys.argv[1].endswith(".gz") else open)(sys.argv[1], "rb") as fp:
    for i in range(8):
        data = fp.read(12 * 65536)
        assert len(data) == 12 * 65536
        d = list(struct.iter_unpack("<III", data))
        out.writerow(
            [i, "PM" if i % 2 else "HPET", int(i >= 4)]
            + spectrum(d, 3579545 if i % 2 else 1e15 / 69841279)
        )
    assert not fp.read(1)
lib.fftw_destroy_plan(plan)
