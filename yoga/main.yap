use "yoga/graph.yap"
use "yoga/dsatur.yap"
use "lib/debug.yap"

fn main()
{
    put g_size = 10;
    put g = YOGA::Graph::Create(g_size);


    YOGA::Graph::AddEdge(g, 2, 4);
    YOGA::Graph::AddEdge(g, 2, 7);
    YOGA::Graph::AddEdge(g, 4, 5);
    YOGA::Graph::AddEdge(g, 5, 7);
    YOGA::Graph::AddEdge(g, 6, 9);


    put coloring = YOGA::DSatur(g, g_size);
    print_arr(coloring.YOGA::Coloring::COLORS, g_size);
    print("\n");
}
