"""Recalcula os três boots a partir de arquivos locais. Python 3.10+, sem privilégios."""

import csv
import io
import json
from pathlib import Path
from statistics import median
import subprocess
import sys

ROOT = Path(__file__).resolve().parent


def require(ok, message):
    if not ok:
        raise ValueError(message)


def read_csv(script, *args):
    result = subprocess.run(
        [sys.executable, "-I", "-B", ROOT / script, *args],
        check=True,
        capture_output=False,
        stdout=subprocess.PIPE,
        text=True,
    )
    return list(csv.DictReader(io.StringIO(result.stdout)))


def total(rows, key):
    return sum(int(row[key]) for row in rows)


def main():
    for trial in (1, 2):
        path = ROOT / "boot1" / f"teste-{trial}.jsonl"
        rows = list(map(json.loads, path.read_text().splitlines()))
        cpus = list(map(str, range(14)))
        windows = [r for r in rows if r.get("phase") == "all"]
        require([w["sample"] for w in windows] == list(range(9)), path)
        require(set(rows[-1]["verified_blocks"]) == set(cpus), path)
        data = [w["cpus"] for w in windows[1:]]
        require(min(w[i]["busy_pct_est"] for w in data for i in cpus) >= 97, path)
        ratio = median(
            24 * sum(w[i]["aperf"] for w in data) / sum(w[i]["mperf"] for w in data)
            for i in cpus
        )
        hits = sum(
            all(24 * w[i]["aperf"] / w[i]["mperf"] >= 29.9 for i in cpus) for w in data
        )
        print(f"Boot 1, ensaio {trial}: {ratio:.5f}x, >=29.9x em {hits}/{len(data)}")
        require(abs(ratio - 28) < 0.01 and not hits, path)

    fixed = read_csv("boot2/metodo/analisar.py")
    full = [r for r in fixed if r["fisicos"] == "14"]
    require((len(fixed), total(fixed, "n_verificados")) == (62, 663), "série fixa")
    require(
        (len(full), total(full, "janelas"), total(full, "atinge_28_9")) == (35, 166, 0),
        "14 físicos",
    )
    print("Boot 2, 14 físicos: 0/166 janelas >=28.9x. Série isolada (online, mediana)")
    isolated = [
        r
        for r in fixed
        if r["arquivo"].startswith(("0333", "0334"))
        and r["config"] == "normal"
        and r["fisicos"] == r["online"] == r["threads"]
    ]
    points = [(int(r["online"]), round(float(r["mediana"]), 3)) for r in isolated]
    print(points)
    require(set(points) == {(4, 30), (5, 29), (6, 28), (14, 28)}, "série isolada")
    moves = read_csv("boot2/metodo/analisar-transicoes.py")
    transitions = [
        tuple(round(float(row[k]), 3) for k in ("antes", "estavel", "depois"))
        for row in moves
    ]
    print("Boot 2, transições:", transitions)
    require(
        transitions == [(28, 27, 27), (27, 28, 28), (28, 27, 28)] + [(28, 28, 28)] * 3,
        "transições",
    )
    mailbox = list(
        map(json.loads, (ROOT / "boot2/pedido-oc.jsonl").read_text().splitlines())
    )
    require(
        [r["status"] for r in mailbox if "status" in r] == [0, 0, 5, 0, 0]
        and mailbox[0]["before"] == mailbox[-2]["after"],
        "mailbox",
    )

    logs = sorted((ROOT / "boot3/linux").glob("*.jsonl"))
    phases = read_csv("boot3/linux/validar.py", *logs)
    require(
        len(logs) == 10 and len(phases) == 55 and total(phases, "calculos") == 3850,
        "fases",
    )
    require(all(r["fisicos"] == r["tarefas"] == "14" for r in phases), "topologia")
    require(
        total(phases, "validas") == 220 and total(phases, "atinge30") == 0, "janelas"
    )
    controls = [r for r in phases if "controle27" in r["fase"]]
    require(
        len(controls) == 1 and abs(float(controls[0]["mediana"]) - 27) < 0.01,
        "controle",
    )
    hits = [r for r in phases if r["pedido"] == "30"]
    peak = max(float(r["maximo"]) for r in phases)
    print(
        f"Boot 3: 0/220 janelas >=29.9x. Pedido 30x em {total(hits, 'validas')} janelas. Máximo individual {peak}x."
    )
    with (ROOT / "bclk/referencia.csv").open() as f:
        refs = list(csv.DictReader(f))
    for ref in ("bclk_pm_mhz", "bclk_hpet_mhz"):
        print(ref, median(float(r[ref]) for r in refs))


if __name__ == "__main__":
    main()
