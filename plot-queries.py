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
    parser.add_argument('input_file', type=Path, help='Path to the JSON file containing query timing results')
    parser.add_argument('-o', '--output_file', type=Path, help='Path to save the output plot image', default=Path('output.png'))
    args = parser.parse_args()

    input_file: Path = args.input_file
    output_file: Path = args.output_file

    # Load timing results from JSON file
    with open(input_file, 'r') as f:
        data = json.load(f)
        database_type: str = data['database_type']
        results: dict[str, list[float]] = data['results']

    # sort queries
    query_paths = sorted(results.keys(), key=natural_sort_key)
    times = [statistics.mean(results[q]) for q in query_paths]
    query_names = [Path(q).stem for q in query_paths]

    # filter away those that are less than 1% of the max time
    max_time = max(times)
    filtered_query_names = []
    filtered_times = []
    for q, t in zip(query_names, times):
        if t >= FILTER_PCT * max_time:
            filtered_query_names.append(q)
            filtered_times.append(t)

    # convert to common unit
    time_unit = 's'
    if database_type != 'sqlite':
        filtered_times = [t / 1000.0 for t in filtered_times]  # convert ms to s

    # Create bar plot
    fig_width = max(10, len(filtered_query_names) * 0.25)  # Minimum 10 inches, 0.25 inches per bar
    plt.figure(figsize=(fig_width, 4))
    plt.title(f'Query Execution Times ({database_type})')
    plt.xlabel('Queries')
    plt.ylabel(f'Average Execution Time ({time_unit})')

    plt.bar(filtered_query_names, filtered_times, color='skyblue')
    plt.xticks(rotation=45, ha='right')  # Rotate labels 45 degrees and align right
    plt.xlim(-0.5, len(filtered_query_names) - 0.5)  # Remove whitespace on sides
    plt.tight_layout()
    plt.grid()

    plt.savefig(output_file)
    print(f"Plot saved to {output_file}")
