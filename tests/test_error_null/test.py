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

run_result = subprocess.run(['./tests/test'],
                             capture_output=True, text=True)

exists = os.path.isfile("./tests/expected.txt")

if not exists:
    test_name = sys.argv[1]

    with open(f'./tests/{test_name}/expected.txt', 'w') as f:
        f.write(run_result.stdout)

    print("NEW")
    exit()


with open(f'./tests/expected.txt', 'r') as f:
    expected = f.read()

if expected != run_result.stdout:
    print("FAIL")
    exit()

print("SUCCESS")
exit()
