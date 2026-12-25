import subprocess
import tempfile
from fractions import Fraction
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent
VERILOG_FILES = ["module.v", "systolic_array.v", "matrix_ops.v", "tb_systolic.v"]


def determinant(M):
    n = len(M)
    a = [[Fraction(x) for x in row] for row in M]
    det = Fraction(1)
    for c in range(n):
        p = next((r for r in range(c, n) if a[r][c] != 0), None)
        if p is None:
            return Fraction(0)
        if p != c:
            a[c], a[p] = a[p], a[c]
            det = -det
        det *= a[c][c]
        for r in range(c + 1, n):
            f = a[r][c] / a[c][c]
            for k in range(c, n):
                a[r][k] -= f * a[c][k]
    return det


def inverse(M):
    n = len(M)
    a = [[Fraction(x) for x in row] + [Fraction(int(i == j)) for j in range(n)]
         for i, row in enumerate(M)]
    for c in range(n):
        p = next((r for r in range(c, n) if a[r][c] != 0), None)
        if p is None:
            return None
        a[c], a[p] = a[p], a[c]
        pv = a[c][c]
        a[c] = [x / pv for x in a[c]]
        for r in range(n):
            if r != c and a[r][c] != 0:
                f = a[r][c]
                a[r] = [x - f * y for x, y in zip(a[r], a[c])]
    return [row[n:] for row in a]


def run_verilog(op, k, A, B, ro, co):
    ra, ca = len(A), len(A[0])
    rb, cb = len(B), len(B[0])
    flat = [op, k] + [v for row in A for v in row] + [v for row in B for v in row]
    try:
        with tempfile.TemporaryDirectory() as tmp:
            Path(tmp, "matrix.txt").write_text(" ".join(str(v) for v in flat))
            sim = str(Path(tmp, "sim"))

            params = [f"-Ptb_systolic.{name}={val}" for name, val in
                      [("RA", ra), ("CA", ca), ("RB", rb), ("CB", cb),
                       ("RO", ro), ("CO", co)]]

            comp = subprocess.run(
                ["iverilog", "-g2012", *params, "-o", sim,
                 *[str(PROJECT_DIR / f) for f in VERILOG_FILES]],
                cwd=tmp, capture_output=True, text=True, timeout=60)
            if comp.returncode != 0:
                return {"error": comp.stderr}

            run = subprocess.run(["vvp", sim], cwd=tmp,
                                 capture_output=True, text=True, timeout=60)
            if run.returncode != 0:
                return {"error": run.stderr}

            lines = [ln.strip() for ln in run.stdout.splitlines()]
            if "RESULTS_START" not in lines or "RESULTS_END" not in lines:
                return {"error": run.stdout}
            s, e = lines.index("RESULTS_START"), lines.index("RESULTS_END")
            return {"matrix": [ln.split() for ln in lines[s + 1:e]]}

    except (FileNotFoundError, subprocess.TimeoutExpired) as error:
        return {"error": str(error)}


def run_simulation(op, k, A, B):
    ra, ca = len(A), len(A[0])
    rb, cb = len(B), len(B[0])

    if op == 0:
        if ca != rb:
            return {"error": f"Multiplication needs columns of A ({ca}) = rows of B ({rb})."}
        result = run_verilog(op, k, A, B, ra, cb)
        result["info"] = f"A ({ra}x{ca}) x B ({rb}x{cb}) = {ra}x{cb} matrix, computed on the systolic array"
        return result

    if op in (1, 2):
        if (ra, ca) != (rb, cb):
            return {"error": f"A is {ra}x{ca} but B is {rb}x{cb}. They must be the same size."}
        result = run_verilog(op, k, A, B, ra, ca)
        result["info"] = "Element-wise operation in Verilog"
        return result

    if op in (3, 4):
        zeros = [[0] * ca for _ in range(ra)]
        if op == 3:
            result = run_verilog(op, k, A, zeros, ra, ca)
            result["info"] = f"{k} x A, computed in Verilog"
        else:
            result = run_verilog(op, k, A, zeros, ca, ra)
            result["info"] = f"Transpose: {ra}x{ca} becomes {ca}x{ra}"
        return result

    if ra != ca:
        return {"error": "Determinant and inverse need a square matrix."}

    if op == 5:
        return {"value": str(determinant(A)), "info": "Determinant of A"}

    inv = inverse(A)
    if inv is None:
        return {"error": "Determinant is 0, so the inverse does not exist."}
    return {"matrix": [[str(x) for x in row] for row in inv],
            "info": "Inverse of A (fractions are exact)"}
