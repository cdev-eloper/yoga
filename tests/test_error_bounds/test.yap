use "yoga/graph.yap"

fn main()
{
    put g = YOGA::Graph::Create(20);

    YOGA::Graph::AddEdge(g, 20,  0  );
    YOGA::Graph::AddEdge(g, 100, 1  );
    YOGA::Graph::AddEdge(g, 0,   100);
}
