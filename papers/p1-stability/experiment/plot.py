"""Render two views of the archived estimator sweep. Run from any directory."""
import csv
import gzip
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = Path(__file__).resolve().parent
profiles = [
    ("0", "Quiet", "#006B63", "-"),
    ("1", "Midpoint", "#384BA0", "--"),
    ("2", "High", "#A44014", "-."),
]


def main():
    traces = {key: [] for key, *_ in profiles}
    with gzip.open(HERE / "measurements.csv.gz", "rt") as f:
        for row in csv.DictReader(f):
            if row["i"] == row["j"] and "+" not in row["gaps_ms"]:
                traces[row["i"]].append((int(row["gaps_ms"]), float(row["margin"])))
    plt.rcParams.update({"font.size": 8, "axes.spines.top": False, "axes.spines.right": False,
                         "axes.spines.left": False, "axes.edgecolor": "#667382",
                         "text.color": "#172836", "axes.labelcolor": "#172836",
                         "xtick.color": "#354859", "ytick.color": "#354859"})
    fig, (full, detail) = plt.subplots(2, 1, figsize=(3.62, 3.30), layout="constrained")
    for ax in (full, detail):
        ax.set_axisbelow(True)
        ax.tick_params(length=0, pad=3)
        ax.grid(axis="y", color="#DFE4E9", lw=.55)
        ax.axhline(0, color="#354859", lw=.8)
        ax.set_ylabel("L1 estimate")
    full.axvspan(880, 970, color="#E7EDF4")
    for key, label, color, style in profiles:
        x, y = zip(*traces[key])
        first, margin = next((g, m) for g, m in traces[key] if m < 0)
        for ax in (full, detail):
            ax.plot(x, y, color=color, ls=style, lw=1.25, label=label)
        detail.scatter(first, margin, color=color, s=17, edgecolor="white", lw=.6, zorder=3)
        detail.annotate(str(first), (first, margin), xytext=(3, 5), textcoords="offset points",
                        color=color, weight="bold")
    full.set(xlim=(0, 1200), ylim=(-.07, .47), xticks=range(0, 1201, 300), yticks=[0, .2, .4])
    full.legend(frameon=False, ncols=3, loc="lower center", bbox_to_anchor=(.5, 1.01),
                borderaxespad=0, handletextpad=.4, columnspacing=1.5)
    detail.set(xlim=(880, 970), ylim=(-.037, .037), xticks=range(880, 971, 15),
               yticks=[-.03, 0, .03], xlabel="Maximum inter-event gap (ms)")
    fig.savefig(HERE / "gap-response.png", dpi=350)


if __name__ == "__main__":
    main()
