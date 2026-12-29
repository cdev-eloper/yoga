import os
import subprocess
import sys

import networkx
import random

def get_g(n, prob, seed):
    return networkx.fast_gnp_random_graph(n, prob, seed=seed)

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

    put coloring = YOGA::DSaturPreColored(g, g_size, precolored);
    print_arr(coloring.YOGA::Coloring::COLORS, g_size);

    print("\\n");

    Chunk::Void(coloring.YOGA::Coloring::COLORS);

    YOGA::Graph::Void(g);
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

for d in dens:
    g_test(get_g(10,  0.1, 42), 41,   3)
    g_test(get_g(10,  0.1, 42), 41,  10)
    g_test(get_g(100, 0.1, 67), 23,  12)
    g_test(get_g(500, 0.1, 69), 200, 21)

if mem_leak:
    print("MEMORY LEAK")
    exit()

print("SUCCESS")
exit()
