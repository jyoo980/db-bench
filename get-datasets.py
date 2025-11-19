#!/usr/bin/python3
import urllib.request
import zipfile

from pathlib import Path


def main():
    dataset_dir = Path("./datasets")
    if not dataset_dir.exists():
        dataset_dir.mkdir()

    # # Download the IMDB dataset
    if not Path("./datasets/imdb.zip").exists():
        wget(
            "https://courses.cs.washington.edu/courses/cse544/25au/IMDB.zip", "imdb.zip"
        )
    extract("./datasets/imdb.zip", "imdb")

    # Download the TPC-H dataset
    if not Path("./datasets/tpch.zip").exists():
        wget(
            "https://tpc.org/TPC_Documents_Current_Versions/temporary_download_files/0C45C260-4DC3-46A2-B231-4C9A80F80BE7-TPC-H-Tool.zip",
            "tpch.zip",
        )
    extract("./datasets/tpch.zip", "tpch")


def wget(url: str, file_name: str):
    print(f"Downloading dataset from '{url}' to './datasets/{file_name}'...")
    urllib.request.urlretrieve(url, filename=f"./datasets/{file_name}")
    print(f"Finished downloading dataset from '{url}' to './datasets/{file_name}'")


def extract(path_to_zip: str, destination: str) -> None:
    with zipfile.ZipFile(path_to_zip, "r") as zip_ref:
        zip_ref.extractall(f"./datasets/{destination}")


if __name__ == "__main__":
    main()
