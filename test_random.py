"""Random tests of the Verilog operations against plain Python."""
import random
import sys

from run_verilog import run_simulation

random.seed(1)


def value():
    return random.choice([-9999, 9999, random.randint(-9999, 9999)])


def matrix(rows, cols):
    return [[value() for _ in range(cols)] for _ in range(rows)]


def expected(op, k, A, B):
    if op == 0:
        return [[sum(a * b for a, b in zip(row, col)) for col in zip(*B)] for row in A]
    if op == 1:
        return [[a + b for a, b in zip(x, y)] for x, y in zip(A, B)]
    if op == 2:
        return [[a - b for a, b in zip(x, y)] for x, y in zip(A, B)]
    if op == 3:
        return [[k * a for a in row] for row in A]
    return [list(col) for col in zip(*A)]


failures = 0
for op, name, count in [(0, "multiply", 200), (1, "add", 25), (2, "subtract", 25),
                        (3, "scale", 25), (4, "transpose", 25)]:
    passed = 0
    for _ in range(count):
        m, n, p = (random.randint(1, 8) for _ in range(3))
        k = value()
        A = matrix(m, n)
        B = matrix(n, p) if op == 0 else matrix(m, n)
        want = [[str(v) for v in row] for row in expected(op, k, A, B)]
        result = run_simulation(op, k, A, B)
        if result.get("matrix") == want:
            passed += 1
        else:
            print(f"FAIL {name} {m}x{n}x{p}: {result.get('error', 'wrong result')}")
    failures += count - passed
    print(f"{name}: {passed}/{count} passed")

sys.exit(1 if failures else 0)
