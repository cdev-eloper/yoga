import os
import subprocess
import sys

from graph_test import get_g, g_str, check_coloring

mem_leak = False

def g_test(g):
    global mem_leak

    s = g_str(g)

    with open("./tests/test.yap", "w") as f:
        f.write(s)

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

    text = run_result.strip().split()

    coloring = [int(t) for t in text]

    if len(coloring) != len(g.nodes):
        print("Coloring has wrong length!", file=sys.stderr)
        exit()

    correct = check_coloring(g, coloring)

    if not correct:
        test_name = sys.argv[1]

        with open(f'./tests/{test_name}/last_fail.txt', 'w') as f:
            s = str(len(g.nodes)) + '\n' + str(g.edges) + '\n' + str(coloring)
            f.write(s)

        print("FAIL")
        exit()

    heap_result = subprocess.run(['python', './heap.py'], cwd="./tests",
                             capture_output=True, text=True)

    if heap_result.returncode != 0:
        print(heap_result.stderr, file=sys.stderr)
        print("Heap procesing failed!", file=sys.stderr)
        print("ABORTED")
        exit()

    if "True" != heap_result.stdout.strip():
        mem_leak = True


dens = [0.01, 0.1, 0.2, 0.5, 0.8, 0.95, 1.0]

for d in dens:
    g_test(get_g(10,  0.1, 42))
    g_test(get_g(100, 0.1, 67))
    g_test(get_g(500, 0.1, 69))

if mem_leak:
    print("MEMORY LEAK")
    exit()

print("SUCCESS")
exit()
