use "yoga/graph.yap"

fn main()
{
    put g = YOGA::Graph::Create(20);

    YOGA::Graph::AddEdge(g, 0, 1);
    YOGA::Graph::AddEdge(g, 1, 0);
    YOGA::Graph::AddEdge(g, 10, 1);
    YOGA::Graph::AddEdge(g, 1, 10);
}
