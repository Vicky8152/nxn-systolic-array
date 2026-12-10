from flask import Flask, render_template, request
from run_verilog import run_simulation

app = Flask(__name__)
MAX_N = 8

@app.route("/")
def home():
    return render_template("index.html", n=2, saved=None, simulation=None)

@app.route("/calculate", methods=["POST"])
def calculate():
    n = int(request.form["n"])
    if n < 1 or n > MAX_N:
        n = 2
    A = [[int(request.form[f"a_{i}_{j}"]) for j in range(n)] for i in range(n)]
    B = [[int(request.form[f"b_{i}_{j}"]) for j in range(n)] for i in range(n)]

    if any(v < -128 or v > 127 for row in A + B for v in row):
        simulation = {"error": "Values must be between -128 and 127."}
    else:
        simulation = run_simulation(n, A, B)

    return render_template("index.html", n=n, saved={"A": A, "B": B},
                           simulation=simulation)

if __name__ == "__main__":
    app.run(debug=True)
