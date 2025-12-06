import json
import matplotlib.pyplot as plt
import re
import statistics

from argparse import ArgumentParser
from pathlib import Path


FILTER_PCT = 0.05

def natural_sort_key(s):
    """Convert string to list of strings and integers for natural sorting"""
    return [int(text) if text.isdigit() else text.lower() for text in re.split(r'(\d+)', s)]


if __name__ == "__main__":
    parser = ArgumentParser()
    parser.add_argument('input_files', type=Path, nargs='+', help='Path(s) to the JSON file(s) containing query timing results')
    parser.add_argument('-o', '--output_dir', type=Path, help='Directory to save the output plot image', default=Path('.'))
    parser.add_argument('--filter', type=float, help='Filter threshold as a percentage of max time [default: 0.05]', default=FILTER_PCT)
    args = parser.parse_args()

    input_files: list[Path] = args.input_files
    output_dir: Path = args.output_dir
    filter_pct: float = args.filter

    # Process each input file
    for input_file in input_files:
        print(f"Processing {input_file}...")

        # Load timing results from JSON file
        with open(input_file, 'r') as f:
            data = json.load(f)
            database_type: str = data['database_type']
            results: dict[str, list[float] | None] = data['results']

        # units
        time_unit = 's'

        # sort queries
        query_paths = sorted(results.keys(), key=natural_sort_key)
        query_names = [Path(q).stem for q in query_paths]

        # compute times
        times_by_query: dict[str, float] = {}
        for path in query_paths:
            exec_times = results[path]
            if exec_times is not None:
                # convert to common unit
                if database_type != 'sqlite':
                    exec_times = [t / 1000.0 for t in exec_times]  # convert ms to s
                times_by_query[path] = statistics.mean(exec_times)

        # maximum time
        max_time = max(times_by_query.values())

        # filter away those that are less than 1% of the max time
        times = []
        filtered_query_names = []
        filtered_times = []
        num_timeouts = 0
        for name, path in zip(query_names, query_paths):
            if path in times_by_query:
                time = times_by_query[path]
                times.append(time)
                if time >= filter_pct * max_time:
                    filtered_query_names.append(name)
                    filtered_times.append(time)
            else:
                num_timeouts += 1

        # report number of timeouts
        if num_timeouts > 0:
            print(f" {num_timeouts} queries timed out and were excluded from the plots.")

        # Create bar plot
        fig_width = max(10, len(filtered_query_names) * 0.25)  # Minimum 10 inches, 0.25 inches per bar
        fig, ax = plt.subplots(figsize=(fig_width, 4))
        fig.suptitle(f'Query Execution Times ({database_type})')
        ax.set_xlabel('Queries')
        ax.set_ylabel(f'Average Execution Time ({time_unit})')

        ax.bar(filtered_query_names, filtered_times, color='skyblue')
        ax.tick_params(axis='x', rotation=45, labelright=True)
        ax.set_xlim(-0.5, len(filtered_query_names) - 0.5)  # Remove whitespace on sides
        fig.tight_layout()
        ax.grid()

        output_file = output_dir / f"{input_file.stem}_bar.png"
        fig.savefig(output_file)
        print(f" box plot saved to {output_file}")

        # Create histogram of times
        fig, ax = plt.subplots(figsize=(8, 4))
        fig.suptitle(f'Query Execution Time Distribution ({database_type})')
        ax.set_xlabel(f'Execution Time ({time_unit})')
        ax.set_ylabel('Number of Queries')

        ax.hist(times, bins=20, color='skyblue', edgecolor='black')
        fig.tight_layout()
        ax.grid()

        output_file = output_dir / f"{input_file.stem}_hist.png"
        fig.savefig(output_file)
        print(f" histogram saved to {output_file}")
