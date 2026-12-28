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

temp = ""
for line in run_result.stdout.splitlines():
    if not line.startswith('[DEBUG]'):
        temp += line + "\n"

run_result = temp

correct = True
text    = run_result.splitlines()
sizes   = [2, 3, 4, 5, 6, 10, 12, 13, 100]

if len(text) != len(sizes) * 2:
    print(f"Expected {len(sizes) * 2} lines!", file=sys.stderr)
    print(f"Got {len(text)} lines!", file=sys.stderr)
    print(comp_result.stderr, file=sys.stderr)

    print("ERROR")
    exit()

correct = True
for s in sizes:
    possible = text[0]
    colors   = text[1]

    included = [False for i in range(s)]

    possible = int(possible.replace("POSSIBLE", "").strip())
    c        = colors.split()

    if possible != 1:
        correct = False
        break

    if len(c) != s:
        correct = False
        break

    for i in range(s):
        c[i] = int(c[i]) - 1

    for i in c:
        included[i] = True

    for i in included:
        if not i:
            correct = False
            break

    text = text[2:]

if not correct:
    test_name = sys.argv[1]

    with open(f'./tests/{test_name}/last_fail.txt', 'w') as f:
        f.write(run_result)

    print("FAIL")
    exit()

print("SUCCESS")
exit()
