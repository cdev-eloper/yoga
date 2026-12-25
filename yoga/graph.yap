use "lib/chunk.yap"
use "lib/debug.yap"
use "lib/dyn.yap"
use "lib/mem.yap"
use "yoga/graph_safety.yap"

seq YOGA::Graph
{
    NODE_AMOUNT,
    NEIGHBORS,      // Dyn<uint64>[NODE_AMOUNT] (Adjecency List)
    DEGREE,         // uint64[NODE_AMOUNT]
}

fn YOGA::Graph::Create(node_amount)
{
    put container  = Chunk::New(YOGA::Graph);

    put degree_arr = Chunk::New(node_amount);
    Mem::Set(degree_arr, 0, node_amount);

    put neighbors  = Chunk::New(node_amount);
    put i = 0;
    lab loop;
        jump end ~ i == node_amount;

        put neighbors.i = Dyn::Create();

        put i = i + 1;
        jump loop;
    lab end;

    put container.YOGA::Graph::NODE_AMOUNT = node_amount;
    put container.YOGA::Graph::NEIGHBORS   = neighbors;
    put container.YOGA::Graph::DEGREE      = degree_arr;

    return container;
}

fn YOGA::Graph::Void(graph)
{
    YOGA::Local::CheckPointer(graph);

    Chunk::Void(graph.YOGA::Graph::DEGREE);

    put arr  = graph.YOGA::Graph::NEIGHBORS;
    put size = graph.YOGA::Graph::NODE_AMOUNT;
    put i    = 0;
    lab loop;
        jump end ~ i == size;

        Dyn::Void(arr.i);
        put i = i + 1;

        jump loop;
    lab end;

    Chunk::Void(arr);
    Chunk::Void(graph);
}

// Returns the index of "other" in "this"'s array.
// -1 if the edge does not exist.
fn YOGA::Graph::FindEdge(graph, this, other)
{
    YOGA::Local::CheckPointer(graph);

    put node_amount =  graph.YOGA::Graph::NODE_AMOUNT;
    put neighbors   = (graph.YOGA::Graph::NEIGHBORS).this;

    put size = Dyn::Size(neighbors);
    put ptr  = Dyn::Ptr( neighbors);

    put i = 0;
    lab loop;
        jump end ~ i == size;

        jump found ~ (ptr.i) == other;

        put i = i + 1;
        jump loop;
    lab end;

    return 0 - 1;

    lab found;
        return i;
}

fn YOGA::Graph::AddEdge(graph, node1, node2)
{
    YOGA::Local::CheckPointer(graph);
    YOGA::Local::CheckNewEdge(graph, node1, node2);

    put node1_dyn = (graph.YOGA::Graph::NEIGHBORS).node1;
    put node2_dyn = (graph.YOGA::Graph::NEIGHBORS).node2;

    Dyn::Push(node1_dyn, node2);
    Dyn::Push(node2_dyn, node1);

    put degree_arr = graph.YOGA::Graph::DEGREE;

    put degree_arr.node1 = (degree_arr.node1) + 1;
    put degree_arr.node2 = (degree_arr.node2) + 1;
}

fn YOGA::Graph::Print(graph)
{
    YOGA::Local::CheckPointer(graph);

    put size_g     = graph.YOGA::Graph::NODE_AMOUNT;
    put degree_arr = graph.YOGA::Graph::DEGREE;

    print("DEGREES: ");
    put size = size_g;
    put i    = 0;
    lab loop_degree;
        jump end_degree ~ size == i;

        print("%d ", [degree_arr.i]);

        put i = i + 1;
        jump loop_degree;
    lab end_degree;

    print("\n");

    put node = 0;
    lab loop_node;
        jump end_node ~ node == size_g;
        print("%d:\t", [node]);


        put neighbors = (graph.YOGA::Graph::NEIGHBORS).node;
        put size      = Dyn::Size(neighbors);
        put ptr       = Dyn::Ptr( neighbors);

        put i = 0;
        lab loop;
            jump end ~ i == size;

            print("%d ", [ptr.i]);

            put i = i + 1;
            jump loop;
        lab end;

        print("\n");

        put node = node + 1;
        jump loop_node;
    lab end_node;
    print("\n");
}
