"""Controle reproduzível com dados sintéticos, sem acesso a hardware."""

import csv, gzip, math, random, statistics, struct, subprocess, sys, tempfile
from pathlib import Path

p = Path(__file__).resolve().parent


def analyze(path):
    r = subprocess.run(
        [sys.executable, "-I", p / "espectro.py", path],
        capture_output=True,
        check=True,
        text=True,
    )
    return list(csv.DictReader(r.stdout.splitlines()))


def osc(u):  # Integral periódica da triangular com valores de -0,5 a +0,5.
    return u * u - u / 2 if u < 0.5 else -u * u + 1.5 * u - 0.5


def fake(out):
    rng = random.Random(453)
    f = 31897.0
    clk = 2394455400.0
    with open(out, "wb") as o:
        for i in range(8):
            rate = 3579545.0 if i & 1 else 1e15 / 69841279
            pp = 0.0 if i < 4 else 0.0046
            t = 0.0
            for j in range(65536):
                t += rng.uniform(0.7e-6, 0.9e-6)
                c = round(t * rate)
                dt = round(rng.gauss(1500, 20))
                a = round(
                    clk * (t + pp * osc(t * f % 1) / f) - dt / 2 + rng.gauss(0, 12)
                )
                o.write(struct.pack("<III", a, c, dt))


with tempfile.TemporaryDirectory(dir="/tmp") as d:
    path = Path(d) / "sim.bin"
    fake(path)
    sim = analyze(path)
    assert len(sim) == 8
    zero = max(float(r["triangular_pp_pct"]) for r in sim[:4])
    on = [float(r["triangular_pp_pct"]) for r in sim[4:]]
    print("Simulação sem SSC, maior amplitude aparente em %", zero)
    print("Simulação de 0,46% a 31897 Hz, resultados em %", on)
    print(
        "Simulação, picos em Hz e fator sobre a mediana da banda",
        [(r["pico_hz"], r["fator"]) for r in sim],
    )
    assert all(abs(float(r["pico_hz"]) - 31897) < 3 for r in sim[4:])
    assert abs(statistics.median(on) - 0.46) < 0.02
m = analyze(p / "amostras.bin.gz")
assert (
    m == list(csv.DictReader((p / "espectro.csv").read_text().splitlines()))
    and len(m) == 8
)
for k in ("pico_hz", "triangular_pp_pct", "bclk_indireto_mhz", "fator"):
    v = [float(r[k]) for r in m]
    print("Físico", k, "mín/med/máx", min(v), statistics.median(v), max(v))
assert all(
    30000 < float(r["pico_hz"]) < 33000 and r["pico_hz"] == r["pico_amplo_hz"]
    for r in m
)
print("Reprodução integral da tabela OK")
