"""Conferência independente das trocas sob carga contínua. Saída CSV."""

import json, statistics, csv, sys
from pathlib import Path

D = Path(__file__).resolve().parents[1]


def need(t):
    if not t:
        raise ValueError("dados incompletos ou divergentes")


def analyze(f):
    d = list(map(json.loads, f.open()))
    r = {x["ev"]: x for x in d}
    need(
        r["restaurado"]["ok"]
        and r["inicial"]["msr"] == r["fim"]["msr"]
        and not r["fim"]["errors"]
    )
    results = r["verificado"]["resultados"]
    need(sorted(z["cpu"] for z in results) == list(range(14)))
    for z in results:
        need(
            z["n"] > 0
            and z["seed"] == 0x123456789ABCDEF1 + 2 * z["cpu"]
            and z["seed"] * pow(1000003, z["n"], 1 << 64) % (1 << 64) == z["result"]
        )
    tsc = statistics.median(z["tsc"] * 1000 / z["ns"] for z in results)
    windows = [x for x in d if x["ev"] == "janela"]
    need(
        [x["stage"] for x in windows]
        == ["aquecimento", "antes", "entrada"] + ["estavel"] * 3 + ["saida", "depois"]
    )

    def ratios(w):
        a, b = w["ini"], w["end"]
        need(set(b["ctl"]) == {33})
        for i in range(14):
            da, dm = [b["raw"][i][j] - a["raw"][i][j] for j in range(2)]
            yield 24 * da / dm, 1e5 * dm / (tsc * (b["ns"] - a["ns"]))

    def summary(stage):
        vals = [v[0] for x in windows if x["stage"] == stage for v in ratios(x)]
        return (
            round(statistics.median(vals), 5),
            round(min(vals), 5),
            round(max(vals), 5),
        )

    trans = [x for x in d if x["ev"] == "transitorio" and x["stage"] == "acionamento"][
        0
    ]["data"]
    return dict(
        arquivo=f.name,
        perfil=r["inicial"]["profile"],
        antes=summary("antes")[0],
        estavel=summary("estavel")[0],
        min_estavel=summary("estavel")[1],
        max_estavel=summary("estavel")[2],
        depois=summary("depois")[0],
        min_busy=round(min(v[1] for x in windows[1:] for v in ratios(x)), 3),
        pico_C=max(x["peak"] for x in d if x["ev"] == "termico"),
        observacoes=len(trans),
        seletor_zero_us=next((x[0] for x in trans if x[1] == 0), None),
        max_198=max(max(x[5:]) for x in trans),
        min_198=min(min(x[5:]) for x in trans),
        reaplicou="reaplicacao" in r,
    )


rows = [analyze(f) for f in sorted((D / "transicoes").glob("*.jsonl"))]
writer = csv.DictWriter(sys.stdout, fieldnames=rows[0].keys(), lineterminator="\n")
writer.writeheader()
writer.writerows(rows)
