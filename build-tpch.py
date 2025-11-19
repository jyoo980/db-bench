import re
import shutil
import subprocess

from argparse import ArgumentParser
from pathlib import Path

VERSION = "3.0.1"

# Any ANSI compiler
CC = "cc"

# Current values for DATABASE are: INFORMIX, DB2, TDAT (Teradata)
#                                  SQLSERVER, SYBASE, ORACLE
# Current values for MACHINE are:  ATT, DOS, HP, IBM, ICL, MVS,
#                                  SGI, SUN, U2200, VMS, LINUX, WIN32
# Current values for WORKLOAD are:  TPCH
DATABASE = "SQLSERVER"
MACHINE = "LINUX"
WORKLOAD = "TPCH"


def build(dir: Path):
    """Builds the TPC-H dbgen tool."""
    # copy the Makefile from makefile.suite
    # need to set CC, DATABASE, MACHINE, WORKLOAD variables in Makefile
    makefile_suite = dir / "makefile.suite"
    makefile = dir / "Makefile"

    # Read the Makefile and replace the variables
    with open(makefile_suite, "r") as f:
        content = f.read()

    # Replace the variables (handles any amount of whitespace)
    content = re.sub(r"^CC\s*=.*$", f"CC = {CC}", content, flags=re.MULTILINE)
    content = re.sub(
        r"^DATABASE\s*=.*$", f"DATABASE = {DATABASE}", content, flags=re.MULTILINE
    )
    content = re.sub(
        r"^MACHINE\s*=.*$", f"MACHINE = {MACHINE}", content, flags=re.MULTILINE
    )
    content = re.sub(
        r"^WORKLOAD\s*=.*$", f"WORKLOAD = {WORKLOAD}", content, flags=re.MULTILINE
    )

    with open(makefile, "w") as f:
        f.write(content)

    # run make in the dbgen directory
    subprocess.run(["make", "-C", str(dir)], check=True)


def run(dir: Path):
    """Runs the dbgen tool to generate data."""
    subprocess.run([str(dir / "dbgen"), "-v", "-f"], check=True, cwd=dir)


if __name__ == "__main__":
    parser = ArgumentParser()
    parser.add_argument("path", type=Path, help="Path to TPC-H dataset zip")
    parser.add_argument(
        "output_dir", type=Path, help="Directory to extract TPC-H dataset to"
    )
    args = parser.parse_args()

    path: Path = args.path.resolve()
    output_dir: Path = args.output_dir.resolve()

    # unzip the archive
    shutil.unpack_archive(path, output_dir)

    # build the dbgen tool
    tpch_dir = output_dir / f"TPC-H V{VERSION}"
    dbgen_dir = tpch_dir / "dbgen"
    build(dbgen_dir)

    # run the dbgen tool to generate data
    run(dbgen_dir)

    # copy all generated .tbl files to output_dir
    for tbl_file in dbgen_dir.glob("*.tbl"):
        print("Copying", tbl_file, "to", output_dir)
        shutil.copy(tbl_file, output_dir)

    # tear down the unzipped directory
    shutil.rmtree(tpch_dir)
