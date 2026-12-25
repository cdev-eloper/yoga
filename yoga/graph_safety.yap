use "yoga/graph.yap"

fn YOGA::Local::CheckPointer(graph)
{
    jump graph_valid ~ graph != 0;
        print("Pointer is 0! 🦶👅\n");
        IO::Exit("");

    lab graph_valid;
}

fn YOGA::Local::BoundsCheck(graph, node)
{
    YOGA::Local::CheckPointer(graph);

    put size = graph.YOGA::Graph::NODE_AMOUNT;
    jump out_of_bounds ~ size <  node;
    jump out_of_bounds ~ size == node;
    return 0;

    lab out_of_bounds;
        print("Node index out of bounds %d >= %d!\n",
              [node, size]);
        IO::Exit("");
}

fn YOGA::Local::CheckNewEdge(graph, node1, node2)
{
    YOGA::Local::CheckPointer(graph);

    YOGA::Local::BoundsCheck(graph, node1);
    YOGA::Local::BoundsCheck(graph, node2);

    put index = YOGA::Graph::FindEdge(graph, node1, node2);

    jump same     ~ node1 == node2;
    jump new_edge ~ index == (0 - 1);
        print("Tried to add an already existing edge (%d, %d)!\n",
              [node1, node2]);
        syscall(SYSCALL::EXIT, 1);

    lab same;
        print("A node must not be connected to itself (%d, %d)!\n",
              [node1, node1]);
        syscall(SYSCALL::EXIT, 1);

    lab new_edge;
}

fn YOGA::Local::CheckDegrees(graph)
{
    YOGA::Local::CheckPointer(graph);

    put arr   = graph.YOGA::Graph::DEGREE;
    YOGA::Local::CheckPointer(arr);

    put size = graph.YOGA::Graph::NODE_AMOUNT;
    put i    = 0;

    jump size_zero ~ size == 0;

    lab loop;
        jump end ~ size == i;

        jump zero     ~ (arr.i) == 0;
        jump too_much ~ (arr.i) ==  size;
        jump too_much ~ (arr.i) >  size;

        put i = i + 1;
        jump loop;
    lab end;
    return 0;

    lab size_zero;
        print("Trying to perform an operation on a graph with size = 0!\n");
        syscall(SYSCALL::EXIT, 1);

    lab zero;
        print("Graph with %d nodes has a disconnected node (id = %d)!\n",
              [size, i]);
        syscall(SYSCALL::EXIT, 1);

    lab too_much;
        print("Graph with %d nodes has a node with degree %d (id = %d)!\n",
              [size, arr.i, i]);
        syscall(SYSCALL::EXIT, 1);
}
