import json
import re
import subprocess

from argparse import ArgumentParser
from pathlib import Path

THIS_DIR = Path(__file__).parent.resolve()

DATABASE_TYPES = ['sqlite', 'postgres', 'mysql']
DATABASE_NAMES = ['imdb', 'tpch']


MYSQL_RE = r'actual time=([\d.]+)\.\.'
POSTGRES_RE = r'Execution Time:\s+([\d.]+)\s+ms'
SQLITE_RE = r'real ([\d.]+)'

def time_query(
    database_type: str,
    database_name: str,
    query_file: Path,
    iterations: int,
    timeout: float | None,
) -> list[float] | None:
    print(f"Timing query from {query_file} on {database_type} database '{database_name}' for {iterations} iterations.")

    # docker environment
    docker_env = { 'EXPLAIN': '1' }
    if timeout is not None:
        docker_env['TIMEOUT'] = str(int(timeout))

    # command to run in docker instance
    docker_cmd = ['./scripts/run-query.sh', database_type, database_name, str(query_file), str(iterations)]

    # command to launch docker
    cmd = ['docker', 'exec'] \
        + [item for k, v in docker_env.items() for item in ('-e', f'{k}={v}')] \
        + [f'db-bench-{database_type}'] \
        + docker_cmd

    # run command
    try:
        result = subprocess.run(cmd, check=True, capture_output=True, text=True)
    except subprocess.CalledProcessError as e:
        print(f"Error executing query: {e.stderr}")
        return None

    # if any error output, print it
    if result.stderr:
        print(f"Error output from query execution:\n{result.stderr}", flush=True)

    # check for timeout
    if '!!!Terminated!!!' in result.stdout or 'ERROR 3' in result.stderr:
        print(f"Query execution timed out after {timeout} seconds.")
        return None

    # Parse execution times from output
    if database_type == 'postgres':
        matches = re.findall(POSTGRES_RE, result.stdout)
        execution_times = [float(match) for match in matches]
    elif database_type == 'mysql':
        explain_blocks = result.stdout.split('EXPLAIN')
        execution_times = []
        for block in explain_blocks[1:]:  # Skip the first empty split
            match = re.search(MYSQL_RE, block)
            assert match is not None, "Could not find execution time in MySQL EXPLAIN output"
            execution_times.append(float(match.group(1)))
    elif database_type == 'sqlite':
        matches = re.findall(SQLITE_RE, result.stdout)
        execution_times = [float(match) for match in matches]
    else:
        raise NotImplementedError(f"Timing not implemented for database type: {database_type}")

    if len(execution_times) != iterations:
        raise ValueError(f"Output parsing failed: {result.stdout}")

    print(f" execution times (ms): {execution_times}")
    return execution_times



if __name__ == "__main__":
    parser = ArgumentParser()
    parser.add_argument('database_type', type=str, help='Type of database to query (e.g., sqlite, postgres)', choices=DATABASE_TYPES)
    parser.add_argument('database_name', type=str, help='Name of the database to connect to', choices=DATABASE_NAMES)
    parser.add_argument('query_paths', type=Path, help='Paths to SQL query files', nargs='+', default=[])
    parser.add_argument('-o', '--output', type=Path, help='Path to the file to write the output file', default=Path('output.json'))
    parser.add_argument('-n', '--iterations', type=int, help='Number of iterations to average over [default: 1]', default=1)
    parser.add_argument('--timeout', type=float, help='Timeout in seconds for each query execution', default=None)
    args = parser.parse_args()

    database_type: str = args.database_type
    database_name: str = args.database_name
    query_paths: list[Path] = [p.resolve() for p in args.query_paths]
    output_file: Path = args.output.resolve()
    iterations: int = args.iterations
    timeout: float | None = args.timeout

    print('================================')
    print(f"Database Type: {database_type}")
    print(f"Database Name: {database_name}")
    print(f"Query Paths: {len(query_paths)}")
    print(f"Output File: {output_file}")
    print(f"Iterations: {iterations}")
    print(f"Timeout: {timeout}")
    print('================================')

    query_results: dict[Path, list[float]] = {}
    for query_path in query_paths:
        print(f"Found query file: {query_path}")

        # relative path of benchmark to THIS_DIR
        rel_query_path = query_path.relative_to(THIS_DIR)
        print(rel_query_path)

        # time the query
        times = time_query(database_type, database_name, rel_query_path, iterations, timeout)
        query_results[rel_query_path] = times

    # write output to json
    with open(output_file, 'w') as f:
        results = {
            'database_type': database_type,
            'database_name': database_name,
            'iterations': iterations,
            'results': {str(k): v for k, v in query_results.items()}
        }

        json.dump(results, f, indent=4)
