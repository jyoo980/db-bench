#!/usr/bin/python3
import urllib.request
import zipfile
import subprocess

from pathlib import Path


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

    # Set up TPC-H queries


def wget(url: str, file_name: str):
    print(f"Downloading benchmarks from '{url}' to './benchmarks/{file_name}'...")
    urllib.request.urlretrieve(url, filename=f"./benchmarks/{file_name}")
    print(f"Finished downloading benchmarks from '{url}' to './benchmarks/{file_name}'")


def extract(path_to_zip: str) -> None:
    with zipfile.ZipFile(path_to_zip, "r") as zip_ref:
        zip_ref.extractall(f"./benchmarks/")


if __name__ == "__main__":
    main()
