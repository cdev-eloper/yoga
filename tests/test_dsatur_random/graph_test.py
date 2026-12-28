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

    put coloring = YOGA::DSatur(g, g_size);
    print_arr(coloring.YOGA::Coloring::COLORS, g_size);

    print("\\n");

    Chunk::Void(coloring.YOGA::Coloring::COLORS);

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
