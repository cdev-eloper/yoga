use "yoga/graph.yap"
use "yoga/dsatur.yap"
use "lib/debug.yap"

fn main()
{
    put sizes = [2, 3, 4, 5, 6, 10, 100];

    put outer_i    = 0;
    put outer_size = 7;
    lab outer;
        jump outer_end ~ outer_i == outer_size;

        put g_size = sizes.outer_i;

        put g = YOGA::Graph::Create(g_size);

        put n1_i    = 0;
        put n1_size = g_size;
        lab n1;
            jump n1_end ~ n1_i == n1_size;

            put n2_i    = n1_i + 1;
            put n2_size = g_size;
            lab n2;
                jump n2_end ~ n2_i == n2_size;

                YOGA::Graph::AddEdge(g, n1_i, n2_i);

                put n2_i = n2_i + 1;

                jump n2;
            lab n2_end;

            put n1_i = n1_i + 1;

            jump n1;
        lab n1_end;

        //YOGA::Graph::Print(g);

        put coloring = YOGA::DSatur(g, g_size - 1);
        print("POSSIBLE %d\n", [coloring.YOGA::Coloring::POSSIBLE]);
        print_arr(coloring.YOGA::Coloring::COLORS, g_size);
        print("\n");

        Chunk::Void(coloring.YOGA::Coloring::COLORS);

        YOGA::Graph::Void(g);
        put outer_i = outer_i + 1;

        jump outer;
    lab outer_end;

    dump_heap("./tests/core");
}
