import os
import subprocess
import sys

comp_result = subprocess.run(['./yascl', './tests/test.yap', './tests/test'],
                             capture_output=True, text=True)

if comp_result.returncode != 0:
    print("Compilation failed!", file=sys.stderr)
    print(comp_result.stderr, file=sys.stderr)
    print("ABORTED")
    exit()

run_result  = subprocess.run(['./tests/test'],
                             capture_output=True, text=True)

temp = ""
for line in run_result.stdout.splitlines():
    if not line.startswith('[DEBUG]'):
        temp += line + "\n"

run_result = temp

heap_result = subprocess.run(['python', './heap.py'], cwd="./tests",
                             capture_output=True, text=True)

if heap_result.returncode != 0:
    print(heap_result.stderr, file=sys.stderr)
    print("Heap procesing failed!", file=sys.stderr)
    print("ABORTED")
    exit()

exists = os.path.isfile("./tests/expected.txt")

if not exists:
    test_name = sys.argv[1]

    with open(f'./tests/{test_name}/expected.txt', 'w') as f:
        f.write(run_result)

    print("NEW")
    exit()


with open(f'./tests/expected.txt', 'r') as f:
    expected = f.read()

if expected != run_result:
    test_name = sys.argv[1]

    with open(f'./tests/{test_name}/last_fail.txt', 'w') as f:
        f.write(run_result)

    print("FAIL")
    exit()

if "True" != heap_result.stdout.strip():
    print("MEMORY LEAK")
    exit()

print("SUCCESS")
exit()
