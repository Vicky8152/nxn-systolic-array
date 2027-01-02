# Systolic Array in Verilog, Runnable from Your Browser

Enter two matrices on a web page and watch a Verilog systolic array multiply them. Python (Flask) sends your inputs to an Icarus Verilog simulation and shows the result.

<!-- Add a screenshot or GIF here: ![Web page](docs/demo.gif) -->
**Live demo:** https://nxn-systolic-array.onrender.com (first load may take a minute)

## Highlights

- Parameterised grid of processing elements (PEs), set by `M` and `P`
- Multiplies rectangular matrices: (M x N) x (N x P)
- Signed 16-bit inputs, 32-bit accumulators
- Web interface for sizes up to 8 x 8
- Docker support

## How it works

A 2 x 2 array:

```
            B col 0      B col 1
               |            |
               v            v
 A row 0 --> [PE 0,0] --> [PE 0,1]
               |            |
               v            v
 A row 1 --> [PE 1,0] --> [PE 1,1]
```

Values of A move right and values of B move down, one PE per clock. Row `i` of A is delayed by `i` cycles and column `j` of B by `j` cycles, so matching values meet in the right PE. Each PE multiplies them and adds to its own total, which becomes one element of the result.

## Performance

A multiplication takes **M + N + P - 2** clock cycles after reset.

| Size (M = N = P) | PEs | Cycles |
|---|---|---|
| 2 | 4 | 4 |
| 4 | 16 | 10 |
| 8 | 64 | 22 |

## Operations

| Operation | Computed in |
|---|---|
| A x B | Verilog systolic array |
| A + B, A - B, k x A, transpose | Verilog (`matrix_ops.v`) |
| Determinant, inverse | Python (exact fractions) |

## Run it

With Docker:

```bash
git clone https://github.com/Vicky8152/nxn-systolic-array.git
cd nxn-systolic-array
docker build -t systolic-array .
docker run -p 10000:10000 systolic-array
```

Then open `http://localhost:10000` on the same computer.

Without Docker, install [Icarus Verilog](https://steveicarus.github.io/iverilog/), then run:

```bash
pip install -r requirements.txt
python app.py
```

Then open `http://127.0.0.1:5000` on the same computer.

## Test it

```bash
python test_random.py
```

This checks 300 random cases (multiply, add, subtract, scale and transpose) against Python.

## Files

| File | Purpose |
|---|---|
| `module.v` | Processing element |
| `systolic_array.v` | PE grid |
| `matrix_ops.v` | Other matrix operations |
| `tb_systolic.v` | Testbench that feeds the inputs |
| `run_verilog.py` | Runs the simulation |
| `app.py`, `templates/` | Web application |

## Limitations and next steps

- Keep `enable` high during a run, as it pauses only the accumulators, not the data movement
- Reset the array before each multiplication
- Next: a UART wrapper to run it on an FPGA board
