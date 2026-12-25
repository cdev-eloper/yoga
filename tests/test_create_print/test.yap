use "yoga/graph.yap"

fn main()
{
    put g = YOGA::Graph::Create(10);

    YOGA::Graph::AddEdge(g, 1, 0);
    YOGA::Graph::AddEdge(g, 1, 2);
    YOGA::Graph::AddEdge(g, 2, 3);
    YOGA::Graph::AddEdge(g, 5, 8);
    YOGA::Graph::AddEdge(g, 8, 9);

    YOGA::Graph::Print(g);
}
