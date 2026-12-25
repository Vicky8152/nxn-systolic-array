from flask import Flask, render_template, request
from run_verilog import run_simulation

app = Flask(__name__)

MAX_DIM = 8
LIMIT = 9999


def read_matrix(prefix, rows, cols):
    return [[int(request.form[f"{prefix}_{i}_{j}"]) for j in range(cols)]
            for i in range(rows)]


@app.route("/")
def home():
    return render_template("index.html", saved=None, simulation=None)


@app.route("/calculate", methods=["POST"])
def calculate():
    try:
        op = int(request.form["op"])
        k = int(request.form.get("k", 1))
        ra, ca = int(request.form["ra"]), int(request.form["ca"])
        rb, cb = int(request.form["rb"]), int(request.form["cb"])

        if op < 0 or op > 6 or any(d < 1 or d > MAX_DIM for d in (ra, ca, rb, cb)):
            raise ValueError("Bad size or operation.")

        A = read_matrix("a", ra, ca)
        B = read_matrix("b", rb, cb)
    except (KeyError, ValueError) as error:
        return render_template("index.html", saved=None,
                               simulation={"error": f"Invalid input: {error}"})

    saved = {"op": op, "k": k, "ra": ra, "ca": ca, "rb": rb, "cb": cb,
             "A": A, "B": B}

    values = [v for row in A + B for v in row] + [k]
    if any(abs(v) > LIMIT for v in values):
        simulation = {"error": f"All values must be between -{LIMIT} and {LIMIT}."}
    else:
        simulation = run_simulation(op, k, A, B)

    return render_template("index.html", saved=saved, simulation=simulation)


if __name__ == "__main__":
    app.run(debug=True)
