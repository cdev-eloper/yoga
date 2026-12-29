import os
import subprocess
import sys

import networkx
import random

import time

import traceback

def get_g(n, prob, seed):
    return networkx.fast_gnp_random_graph(n, prob, seed=seed)

def to_int(s):
    split = s.split()

    return [int(i) for i in split]

def g_create_str(g):
    s = ""

    for e in g.edges:
        n1 = e[0]
        n2 = e[1]
        s += f"    YOGA::Graph::AddEdge(g, {n1}, {n2});\n"

    return s

def precolored_str(precolored):
    s = """
    put precolored = Dyn::Create();
"""
    for p in precolored:
        s += f"    Dyn::Push(precolored, {p});\n"

    return s

def g_str(g, precolored):
    return f"""
use "yoga/graph.yap"
use "yoga/dsatur.yap"
use "lib/debug.yap"

fn main()
{{
    put g_size = {len(g.nodes)};
    put g = YOGA::Graph::Create(g_size);

{precolored_str(precolored)}

{g_create_str(g)}

    put coloring = YOGA::DSaturPreColoredTest(g, g_size, precolored, Bool::TRUE);
}}
    """

def check_coloring(g, coloring):
    for node in range(len(g.nodes)):
        e = g.edges(node)

        my_color = coloring[node]

        for edge in e:
            other = edge[1]

            other_color = coloring[other]

            if my_color == other_color:
                return False

    return True


mem_leak = False

def g_test(g, seed, amount):
    global mem_leak


    precolored = []
    pc         = 1

    random.seed(seed)

    uncol = list(g.nodes).copy()
    for s in range(amount):
        rand_ind = random.randrange(len(uncol))
        node     = uncol[rand_ind]

        precolored.append(node)
        precolored.append(pc)

        pc += 1

        uncol.pop(rand_ind)

    s = g_str(g, precolored)

    with open("./tests/test.yap", "w") as f:
        f.write(s)

    comp_result = subprocess.run(['./yascl', './tests/test.yap', './tests/test'],
                                  capture_output=True, text=True)

    if comp_result.returncode != 0:
        traceback.print_stack(file=sys.stderr)

        print("Compilation failed!", file=sys.stderr)
        print(comp_result.returncode, file=sys.stderr)
        print(comp_result.stderr, file=sys.stderr)
        print("ABORTED")
        exit()

    run_result = subprocess.run(['./tests/test'],
                                  capture_output=True, text=True)

    result = []
    for line in run_result.stdout.splitlines():
        if line.startswith('[DEBUG]'):
           continue
        if len(line) == 0:
            continue
        result.append(line)
    correct = True

    temp = []

    for i in range(1):
        ite = {}

        ite["colors"]     = to_int(result[1])
        ite["saturation"] = to_int(result[3])
        ite["uncol_deg"]  = to_int(result[5])
        ite["uncolored"]  = to_int(result[7])

        temp.append(ite)

        result = result[10:]

    results = temp[0]

    correct = True

    # Check color arrays
    colors = [0 for i in range(len(g.nodes))]
    for c in range(0, len(precolored), 2):
        node  = precolored[c + 0]
        color = precolored[c + 1]

        colors[node] = color

    if colors != results["colors"]:
        correct = False

    # Check saturation degrees
    col = colors
    sat_degrees = []
    for node in range(len(g.nodes)):
        colors = set()

        for edge in g.edges(node):
            other = edge[1]

            other_col = col[other]
            if other_col == 0:
                continue

            colors.add(other_col)

        sat_degrees.append(len(colors))

    if results["saturation"] != sat_degrees:
        correct = False

    # Check Degrees in uncolored subgraph
    g_copy = g.copy()
    for c in range(0, len(precolored), 2):
        node  = precolored[c + 0]
        color = precolored[c + 1]

        g_copy.remove_node(node)

    for node in g_copy.nodes:
        deg = g_copy.degree(node)

        if deg != results["uncol_deg"][node]:
            correct = False

    # Check uncolored
    max_val = len(g.nodes) - 1
    min_val = 0
    unexpected = set()

    for c in range(0, len(precolored), 2):
        node  = precolored[c + 0]
        color = precolored[c + 1]

        unexpected.add(node)

    length = len(g.nodes) - len(precolored) // 2

    uncol = results["uncolored"]

    for element in range(length):
        e = uncol[element]

        if e > max_val:
            correct = False
        if e < min_val:
            correct = False
        if e in unexpected:
            correct = False

    if not correct:
        test_name = sys.argv[1]

        with open(f'./tests/{test_name}/last_fail.txt', 'w') as f:
            s = str(len(g.nodes)) + '\n' + str(g.edges) + '\n' + str(coloring)
            f.write(s)

        print("FAIL")
        exit()

"""
    heap_result = subprocess.run(['python', './heap.py'], cwd="./tests",
                             capture_output=True, text=True)

    if heap_result.returncode != 0:
        print(heap_result.stderr, file=sys.stderr)
        print("Heap procesing failed!", file=sys.stderr)
        print("ABORTED")
        exit()

    if "True" != heap_result.stdout.strip():
        mem_leak = True
"""

dens = [0.01, 0.1, 0.2, 0.5, 0.8, 0.95, 1.0]

a = 0

for d in dens:
    a += 2394

    g_test(get_g(10,  d, 42 + a), 41   + a,   3)
    g_test(get_g(10,  d, 42 + a), 41   + a,  10)
    g_test(get_g(50,  d, 67 + a), 23   + a,  12)

g_test(get_g(500, 0.1, 69), 200, 500)
g_test(get_g(500, 0.1, 72), 200, 250)
g_test(get_g(500, 0.1, 73), 200, 0  )

g_test(get_g(500, 0.0, 73), 200, 0  )
g_test(get_g(50,  1.0, 73), 200, 0  )

if mem_leak:
    print("MEMORY LEAK")
    exit()

print("SUCCESS")
exit()
