#!/usr/bin/python3
import urllib.request
import zipfile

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
    extract("./benchmarks/job.zip", "job")

    # TODO: TPC-H queries.


def wget(url: str, file_name: str):
    print(f"Downloading benchmarks from '{url}' to './benchmarks/{file_name}'...")
    urllib.request.urlretrieve(url, filename=f"./benchmarks/{file_name}")
    print(f"Finished downloading benchmarks from '{url}' to './benchmarks/{file_name}'")


def extract(path_to_zip: str, destination: str) -> None:
    with zipfile.ZipFile(path_to_zip, "r") as zip_ref:
        zip_ref.extractall(f"./benchmarks/")


if __name__ == "__main__":
    main()
