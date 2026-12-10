import subprocess
import tempfile
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent

def run_simulation(n, A, B):
    flat = [v for row in A for v in row] + [v for row in B for v in row]
    try:
        with tempfile.TemporaryDirectory() as tmp:
            Path(tmp, "matrix.txt").write_text(" ".join(str(v) for v in flat))
            sim = str(Path(tmp, "sim"))

            comp = subprocess.run(
                ["iverilog", "-g2012", f"-Ptb_systolic.N={n}", "-o", sim,
                 str(PROJECT_DIR / "module.v"),
                 str(PROJECT_DIR / "systolic_array.v"),
                 str(PROJECT_DIR / "tb_systolic.v")],
                cwd=tmp, capture_output=True, text=True, timeout=60)
            if comp.returncode != 0:
                return {"error": comp.stderr}

            run = subprocess.run(["vvp", sim], cwd=tmp,
                                 capture_output=True, text=True, timeout=60)
            if run.returncode != 0:
                return {"error": run.stderr}
            return {"output": run.stdout}

    except (FileNotFoundError, subprocess.TimeoutExpired) as error:
        return {"error": str(error)}
