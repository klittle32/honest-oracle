#!/usr/bin/env python3
"""Scaffold an eval workspace from evals.json.

Creates the directory layout that grading/aggregation/viewer tooling expects:

    <workspace>/iteration-<N>/eval-<id>/
        eval_metadata.json
        <config>/run-1/
            outputs/            <- the run's saved review goes here
            eval_metadata.json  <- copy, so the viewer finds the prompt

Usage:
    python evals/setup_workspace.py                 # iteration-1, configs: with_skill,without_skill
    python evals/setup_workspace.py --iteration 2 --configs with_skill
"""
import argparse
import json
import pathlib

HERE = pathlib.Path(__file__).resolve().parent          # evals/
REPO = HERE.parent                                       # repo root


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--iteration", type=int, default=1)
    ap.add_argument("--configs", nargs="+", default=["with_skill", "without_skill"])
    ap.add_argument("--workspace", type=pathlib.Path,
                    default=REPO / "honest-oracle-workspace")
    args = ap.parse_args()

    evals = json.loads((HERE / "evals.json").read_text())["evals"]
    iter_dir = args.workspace / f"iteration-{args.iteration}"

    for e in evals:
        meta = {"eval_id": e["id"], "eval_name": e["name"],
                "prompt": e["prompt"], "assertions": e["expectations"]}
        eval_dir = iter_dir / f"eval-{e['id']}"
        eval_dir.mkdir(parents=True, exist_ok=True)
        (eval_dir / "eval_metadata.json").write_text(json.dumps(meta, indent=2))
        for c in args.configs:
            run = eval_dir / c / "run-1"
            (run / "outputs").mkdir(parents=True, exist_ok=True)
            (run / "eval_metadata.json").write_text(json.dumps(meta, indent=2))

    print(f"Scaffolded {iter_dir} ({len(evals)} evals x {len(args.configs)} configs)")


if __name__ == "__main__":
    main()
