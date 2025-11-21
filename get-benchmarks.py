#!/usr/bin/python3
import urllib.request
import zipfile
import subprocess

from pathlib import Path

TPCH_Q15 = """with
revenue0 (supplier_no, total_revenue) as (
select
    l_suppkey,
    sum(l_extendedprice * (1 - l_discount))
from
    lineitem
where
    l_shipdate >= date '1996-01-01'
    and l_shipdate < date '1996-01-01' + interval '3' month
group by
    l_suppkey)"""


def main():
    benchmark_dir = Path("./benchmarks")
    if not benchmark_dir.exists():
        benchmark_dir.mkdir()

    # Download the JOB queries
    if not Path("./benchmarks/job.zip").exists():
        wget(
            "https://github.com/jyoo980/join-order-benchmark/archive/refs/heads/master.zip",
            "job.zip",
        )
    extract("./benchmarks/job.zip")
    try:
        subprocess.run(
            ["mv", "./benchmarks/join-order-benchmark-master/", "./benchmarks/job"]
        )

        # remove fkindexes.sql
        subprocess.run(
            [
                "rm",
                "-f",
                "./benchmarks/job/fkindexes.sql",
            ],
            check=True,
            capture_output=True,
            text=True,
        )

        # remove schema.sql
        subprocess.run(
            [
                "rm",
                "-f",
                "./benchmarks/job/schema.sql",
            ],
            check=True,
            capture_output=True,
            text=True,
        )

    except subprocess.CalledProcessError as e:
        print(f"Command failed with return code {e.returncode}")
        print("Error output:", e.stderr)

    # Download the TPC-H queries
    if not Path("./benchmarks/tpch.zip").exists():
        wget(
            "https://github.com/jyoo980/doris/archive/refs/heads/master.zip",
            "tpch.zip",
        )
    extract("./benchmarks/tpch.zip")

    # Create the folder to copy the TPC-H queries to.
    tpch_query_folder = Path("./benchmarks/tpch")
    if not tpch_query_folder.exists():
        tpch_query_folder.mkdir(parents=True)
    try:
        subprocess.run(
            [
                "cp",
                "-r",
                "./benchmarks/doris-master/tools/tpch-tools/queries/",
                "./benchmarks/tpch/",
            ],
            check=True,
            capture_output=True,
            text=True,
        )
        subprocess.run(["rm", "-rf", "./benchmarks/doris-master/"])
    except subprocess.CalledProcessError as e:
        print(f"Command failed with return code {e.returncode}")
        print("Error output:", e.stderr)

    # Fix TPC-H q15 by prepending the with clause
    q15_path = Path("./benchmarks/tpch/queries/q15.sql")
    original_q15 = q15_path.read_text()
    fixed_q15 = TPCH_Q15 + "\n" + original_q15
    q15_path.write_text(fixed_q15)


def wget(url: str, file_name: str):
    print(f"Downloading benchmarks from '{url}' to './benchmarks/{file_name}'...")
    urllib.request.urlretrieve(url, filename=f"./benchmarks/{file_name}")
    print(f"Finished downloading benchmarks from '{url}' to './benchmarks/{file_name}'")


def extract(path_to_zip: str) -> None:
    with zipfile.ZipFile(path_to_zip, "r") as zip_ref:
        zip_ref.extractall(f"./benchmarks/")


if __name__ == "__main__":
    main()
