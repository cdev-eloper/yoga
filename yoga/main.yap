
use "yoga/graph.yap"
use "yoga/dsatur.yap"
use "lib/debug.yap"

fn main()
{
    put g_size = 10;
    put g = YOGA::Graph::Create(g_size);


    YOGA::Graph::AddEdge(g, 0, 5);
    YOGA::Graph::AddEdge(g, 2, 6);
    YOGA::Graph::AddEdge(g, 2, 8);
    YOGA::Graph::AddEdge(g, 3, 4);
    YOGA::Graph::AddEdge(g, 4, 5);
    YOGA::Graph::AddEdge(g, 5, 9);


    put precolored = Dyn::Create();
    Dyn::Push(precolored, 0);
    Dyn::Push(precolored, 9);


    put coloring = YOGA::DSaturPreColoredTest(g, g_size, precolored, Bool::FALSE);

    print_arr(coloring.YOGA::Coloring::COLORS, g_size);
    print("\n");

    Chunk::Void(coloring.YOGA::Coloring::COLORS);

    Dyn::Void(precolored);

    YOGA::Graph::Void(g);

    // dump_heap("./tests/core");
}
