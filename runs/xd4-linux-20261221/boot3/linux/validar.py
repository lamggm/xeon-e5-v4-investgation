import json, csv, sys
from pathlib import Path
from statistics import median


def check(cond, msg):
    if not cond:
        raise ValueError(msg)


def analyze(p):
    lines = [json.loads(l) for l in p.read_text().splitlines()]
    check(
        lines[0]["ev"] == "pre"
        and lines[-1]["ev"] == "auditado"
        and lines[-1]["ok"]
        and lines[-2]["ev"] == "retorno"
        and lines[-2]["regs"] == lines[0]["regs"]
        and set(lines[-2]["gov"]) == {"schedutil"}
        and not any(r["ev"] == "erro" for r in lines),
        "auditoria",
    )
    summary = []
    for pos, e in enumerate(lines):
        if e["ev"] != "inicio":
            continue
        g = lines[pos + 1 : pos + 6]
        workers = lines[pos + 6]
        check(
            [s.get("j") for s in g] == list(range(5)) and workers["ev"] == "resultados",
            "formato",
        )
        chosen = e["chosen"]
        rs = {
            (i, j): (a, b, cy, cpu, n, x)
            for i, j, a, b, cy, cpu, n, x in workers["rows"]
        }
        check(
            len(workers["rows"]) == len(rs) == 5 * len(chosen)
            and len(set(chosen)) == len(chosen),
            "duplicado",
        )
        for i in chosen:
            for j in range(5):
                a, b, cy, cpu, n, x = rs[i, j]
                check(
                    0 < n
                    and n % 65536 == 0
                    and (0x123456789ABCDEF1 + 2 * i + 64 * j)
                    * pow(1000003, n, 1 << 64)
                    % (1 << 64)
                    == x,
                    "resultado",
                )
                check(
                    0 < b - a < 350000000 and 0 < cpu and 2.35 < cy / (b - a) < 2.45,
                    "duração ou TSC",
                )
        prev = e["snap"]
        ratios = []
        util = []
        work = []
        peaks = []
        watts = []
        status = set()
        limits = set()
        overlaps = []
        requests = set()
        effective = []
        ok = hits = 0
        for j, s in enumerate(g):
            now = s["snap"]
            if j == 0:
                prev = now
                continue
            group = []
            busy = []
            bounds = []
            for i in chosen:
                a, b, cy, cpu, n, x = rs[i, j]
                t0, a0, m0 = prev["counters"][i]
                t1, a1, m1 = now["counters"][i]
                check(
                    t1 > t0
                    and a1 > a0
                    and m1 > m0
                    and t0 > rs[i, 0][0]
                    and t1 < rs[i, 4][1],
                    "tempo dos contadores",
                )
                bounds.append((max(t0, a), min(t1, b)))
                ratio = 24 * (a1 - a0) / (m1 - m0)
                busy.extend([(m1 - m0) / (t1 - t0) / 2.394454, cpu / (b - a)])
                group.append(ratio)
                work.append(n * 3000 / (b - a))
                status.add(now["status"][i])
                requests.add(now["req"][i] >> 8)
            overlap = (
                min(r[1] for r in bounds) - max(r[0] for r in bounds)
            ) / 250000000
            overlaps.append(overlap)
            valid = overlap >= 0.95 and 0.97 <= min(busy) <= max(busy) <= 1.03
            ok += int(valid)
            hits += int(
                valid
                and set(i % 14 for i in chosen) == set(range(14))
                and min(group) >= 29.9
            )
            util += busy
            ratios += group
            effective.append(group)
            peaks.append(s["peak"])
            watts.append(s["watts"])
            limits.add(hex(int(now["limit"], 16) & 65535))
            if e["request"]:
                check(set(now["req"]) == {e["request"] << 8}, "pedido lido")
            prev = now
        summary.append(
            dict(
                arquivo=p.name,
                fase=e["label"],
                fisicos=len(set(i % 14 for i in chosen)),
                tarefas=len(chosen),
                pedido=e["request"],
                lido="/".join(map(str, sorted(requests))),
                status="/".join(map(str, sorted(status))),
                minimo=round(min(ratios), 5),
                mediana=round(median(ratios), 5),
                maximo=round(max(ratios), 5),
                ocupacao_min=round(100 * min(util), 3),
                sobreposicao_min=round(100 * min(overlaps), 3),
                validas=ok,
                atinge30=hits,
                imul_MHz=round(median(work), 2),
                pico=max(peaks),
                watts=round(sum(watts) / 4, 2),
                ativo690="/".join(sorted(limits)),
                calculos=len(rs),
                por_cpu=" ".join(
                    f"{i}={median(col):.4f}" for i, col in zip(chosen, zip(*effective))
                ),
            )
        )
    check(summary, "sem fases")
    return summary


if __name__ == "__main__":
    data = [r for p in map(Path, sys.argv[1:]) for r in analyze(p)]
    writer = csv.DictWriter(sys.stdout, fieldnames=data[0])
    writer.writeheader()
    writer.writerows(data)
