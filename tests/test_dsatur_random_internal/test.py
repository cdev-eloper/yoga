import os
import subprocess
import sys

import networkx

def get_g(n, prob, seed):
    return networkx.fast_gnp_random_graph(n, prob, seed=seed)

def g_create_str(g):
    s = ""

    for e in g.edges:
        n1 = e[0]
        n2 = e[1]
        s += f"    YOGA::Graph::AddEdge(g, {n1}, {n2});\n"

    return s

def g_str(g):
    return f"""
use "yoga/graph.yap"
use "yoga/dsatur.yap"
use "lib/debug.yap"

fn main()
{{
    put g_size = {len(g.nodes)};
    put g = YOGA::Graph::Create(g_size);


{g_create_str(g)}

    put precolored = Dyn::Create();

    put coloring = YOGA::DSaturPreColoredTest(g, g_size, precolored, Bool::TRUE);

    Chunk::Void(coloring.YOGA::Coloring::COLORS);

    Dyn::Void(precolored);

    YOGA::Graph::Void(g);

    dump_heap("./tests/core");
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

    result = []
    for line in run_result.stdout.splitlines():
        if line.startswith('[DEBUG]'):
           continue
        if len(line) == 0:
            continue
        result.append(line)


    correct = True

    iters = len(result) // 10
    if (len(result) % 10) != 8 or iters != len(g.nodes):
        print("Misformated Output!", file=sys.stderr)
        print("ERROR")
        exit()

    temp = []

    for i in range(iters):
        ite = {}

        ite["colors"]     = to_int(result[1])
        ite["saturation"] = to_int(result[3])
        ite["uncol_deg"]  = to_int(result[5])
        ite["uncolored"]  = to_int(result[7])
        ite["best"]       = int(result[8].replace("Best node: ", ""))
        ite["best_col"]   = int(result[9].replace("Chosen color: ", ""))

        temp.append(ite)

        result = result[10:]

    ite = {}

    ite["colors"]     = to_int(result[1])
    ite["saturation"] = to_int(result[3])
    ite["uncol_deg"]  = to_int(result[5])
    ite["uncolored"]  = to_int(result[7])

    temp.append(ite)
    results = temp

    # Check color arrays
    colors = [0 for i in range(iters)]
    for i in range(iters):
        best_col = (results[i]["best_col"])
        best     = (results[i]["best"])

        colors[best] = best_col

        if colors != results[i + 1]["colors"]:
            correct = False

    # Check saturation degrees
    for i in range(iters + 1):
        sat = results[i]["saturation"]
        col = results[i]["colors"]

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

        if sat != sat_degrees:
            correct = False

    # Check degrees in uncolored subgraph
    start_degrees = [g.degree(i) for i in range(len(g.nodes))]
    if start_degrees != results[0]["uncol_deg"]:
        correct = False

    # Check Degrees in uncolored subgraph
    g_copy = g.copy()
    for i in range(iters):
        best     = (results[i]["best"])

        g_copy.remove_node(best)

        exp = results[i + 1]["uncol_deg"]

        for node in g_copy.nodes:
            deg = g_copy.degree(node)

            if deg != exp[node]:
                correct = False

    # Check uncolored
    max_val = len(g.nodes) - 1
    min_val = 0
    unexpected = set()

    for i in range(iters + 1):
        length = (iters) - i

        rest  = results[i]
        uncol = rest["uncolored"]

        for element in range(length):
            e = uncol[element]

            if e > max_val:
                correct = False
            if e < min_val:
                correct = False
            if e in unexpected:
                correct = False

        if "best" in rest:
            unexpected.add(rest["best"])

    # Check decisions
    g_copy = g.copy()
    for i in range(iters):
        rest = results[i]

        possible = []

        best       = rest["best"]
        saturation = rest["saturation"]
        uncol_deg  = rest["uncol_deg"]

        nodes = g_copy.nodes

        best_sat = -1
        best_uco = -1
        for node in nodes:
            node_sat = saturation[node]
            node_uco = uncol_deg[ node]

            if node_sat >  best_sat:
                possible = [node]

                best_sat = node_sat
                best_uco = node_uco

            elif node_sat == best_sat:
                if node_uco > best_uco:
                    possible = [node]

                    best_sat = node_sat
                    best_uco = node_uco
                elif node_uco == best_uco:
                    possible.append(node)

        if best not in possible:
            correct = False

        g_copy.remove_node(best)

    if not correct:
        test_name = sys.argv[1]

        with open(f'./tests/{test_name}/last_fail.txt', 'w') as f:
            s = run_result.stdout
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

def to_int(s):
    split = s.split()

    return [int(i) for i in split]

# Test some edge cases
g_test(get_g(100,  0.0, 42))
g_test(get_g(100,  1.0, 67))

seeds = [2321, 123, 3443, 54345, 345435, 12930, 23244]

for seed in seeds:
    g_test(get_g(100,  0.3, seed))

for seed in seeds:
    g_test(get_g(50,  0.5, seed))

if mem_leak:
    print("MEMORY LEAK")
    exit()

print("SUCCESS")
exit()
