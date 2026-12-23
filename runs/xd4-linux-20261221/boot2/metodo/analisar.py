"""Recalcula resultados dos JSONL. Somente leitura de arquivos, sem privilégio."""

import csv, json, sys, statistics as st
from pathlib import Path

D = Path(__file__).resolve().parents[1]


def one(path):
    rows = [json.loads(l) for l in path.read_text().splitlines()]
    by = {r["ev"]: r for r in rows}
    b = by["inicial"]
    cfg = b["args"]
    sel = b["selected"]
    fields = dict(
        arquivo=path.name,
        config=cfg["profile"],
        fisicos=cfg["n"],
        online=b.get("online", 28),
        threads=len(sel),
        pedido=cfg["r"],
        ajustes="+".join(k for k in ("epb", "tdp", "eet", "late") if cfg[k]) or "-",
        restaurado=by.get("restaurado", {}).get("ok", False),
    )
    if not fields["restaurado"] or "erro" in by:
        raise ValueError("erro ou restauração inconclusiva")
    if (
        by["restauracao"]["package"] != b["package"]
        or by["restauracao"]["throttle"] != b["throttle"]
        or by["restauracao"]["errors"]
        or by["restauracao"]["schedutil"] != b.get("online", 28)
    ):
        raise ValueError("restauração divergente")
    samples = [r for r in rows if r["ev"] == "amostra"]
    seq = by.get("seletor", {}).get("us_value", [])
    fields.update(
        seletor_inicial="".join(str(int(x[1], 16) >> 63) for x in seq) or "-",
        seletor_em_carga="".join(str(int(r["sel"], 16) >> 63) for r in samples) or "-",
    )
    if len(samples) != cfg["windows"] or [r["k"] for r in samples] != list(
        range(len(samples))
    ):
        raise ValueError("amostras")
    if not samples:
        return fields
    results = by["verificado"]["resultados"]
    if sorted(z["cpu"] for z in results) != sorted(sel):
        raise ValueError("afinidade")
    for z in results:
        if (
            z["seed"] != 0x123456789ABCDEF1 + 2 * z["cpu"]
            or z["n"] <= 0
            or z["n"] % 524288
            or z["ns"] < (cfg["windows"] * 500 + 350) * 1000000
            or z["seed"] * pow(1000003, z["n"], 1 << 64) % (1 << 64) != z["result"]
        ):
            raise ValueError("cálculo divergente")
    a = samples[1:]
    tsc = st.median(z["tsc"] * 1000 / z["ns"] for z in results)
    per_cpu = [
        24 * sum(r["delta"][i][0] for r in a) / sum(r["delta"][i][1] for r in a)
        for i in sel
    ]
    ratio = st.median(per_cpu)
    busy = lambda r, i: 100000 * r["delta"][i][1] / (tsc * r["ns"])
    use = [busy(r, i) for r in a for i in sel]
    idle = [busy(r, i) for r in a for i in range(b.get("online", 28)) if i not in sel]
    hit = lambda lim: sum(
        all(
            r["delta"][i][1] > 0
            and 24 * r["delta"][i][0] / r["delta"][i][1] >= lim
            and busy(r, i) >= 97
            for i in sel
        )
        for r in a
    )
    hexes = lambda g: "|".join(sorted(set(hex(int(r["limit"], 16) & g) for r in a)))
    uniq = lambda g: "|".join(map(str, sorted({r[g][i] for r in a for i in sel})))
    fields.update(
        janelas=len(a),
        n_verificados=len(results),
        pedido_lido=uniq("ctl"),
        status198=uniq("status"),
        mediana=round(ratio, 5),
        min_cpu=round(min(per_cpu), 5),
        max_cpu=round(max(per_cpu), 5),
        min_busy=round(min(use), 2),
        max_fora=round(max(idle, default=0), 2),
        atinge_28_9=hit(28.9),
        atinge_29_9=hit(29.9),
        tsc_MHz=round(tsc, 3),
        bclk_estimado=round(tsc / 24, 4),
        MHz=round(tsc * ratio / 24, 2),
        imul_MHz_estimado=round(st.median(z["n"] * 3000 / z["ns"] for z in results), 2),
        watts=round(sum(r["w"] * r["ns"] for r in a) / sum(r["ns"] for r in a), 3),
        pico_C=max(r["peak"] for r in samples),
        ativo690=hexes(0xFFFF),
        historico690=hexes(0xFFFF0000),
    )
    if "perf" in a[0]:
        tick = sum(x["perf"]["pclk"][0] for x in a)
        if tick <= 0:
            raise ValueError("pclk")
        for name in ("pclk", "os", "thermal", "power"):
            triplets = [r["perf"][name] for r in a]
            if any(e != t or t == 0 for _, e, t in triplets):
                raise ValueError("multiplexação PCU")
            fields[name + "_pct"] = round(sum(t[0] for t in triplets) * 100 / tick, 4)
        fields["smi"] = sum(r["perf"]["smi"][0] for r in a)
        fields["rapl_ticks"] = sum(r["perf"]["rapl"][0] for r in a)
    return fields


if __name__ == "__main__":
    result = []
    for f in sorted((D / "ensaios").glob("*.jsonl")):
        try:
            result.append(one(f))
        except (KeyError, ValueError, IndexError) as exc:
            print(f.name, exc, file=sys.stderr)
            if "--parcial" not in sys.argv:
                raise
    header = list(dict.fromkeys(k for d in result for k in d))
    out = csv.DictWriter(sys.stdout, fieldnames=header, lineterminator="\n")
    out.writeheader()
    out.writerows(result)
