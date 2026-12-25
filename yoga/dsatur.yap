fn YOGA::Local::UnorderedDelete(arr, size, index)
{
    YOGA::Local::CheckPointer(arr);
    jump done ~ index == size - 1;

    put arr.index = arr.(size - 1);

    lab done;
}

// Returns a YOGA::Coloring
// limit is the upper bound for the amount of colors. Use -1 for no real limit.
fn YOGA::DSatur(g, limit)
{
    YOGA::Local::CheckPointer(g);
    YOGA::Local::CheckDegrees(g);

    put size  = g.YOGA::Graph::NODE_AMOUNT;
    put d_arr = g.YOGA::Graph::DEGREE;
    put neigh = g.YOGA::Graph::NEIGHBORS;

    // Saturation degrees
    put satur = Chunk::New(size);
    Mem::Set(satur, 0, size);

    // Degrees of the nodes in the uncolored subgraph
    put u_deg = Chunk::New(size);
    Mem::CpyF(u_deg, d_arr, size);

    // Array of uncolored nodes
    put uncol = Chunk::New(size);
    Mem::Set(uncol, 0, size);

    // Buffer for color operations
    put buff = Chunk::New(limit);

    put step = 0;
    lab loop;
        jump end ~ size == step;

        put step = step + 1;
        jump loop;
    lab end;

    Chunk::Void(satur);
    Chunk::Void(u_deg);
    Chunk::Void(uncol);
    Chunk::Void(buff);
}

fn YOGA::Local::DSBestCandidate(g, satur, u_deg, uncol, step)
{
    put best_satur = 0 - 1;
    put best_u_deg = 0 - 1;
    put best       = 0;

    put size = step;
    put i    = 0;
    lab loop;
        jump end ~ size == i;

        put index = uncol.i;
        put s     = satur.index;
        put u     = u_deg.index;

        jump update   ~ s < best_satur;
        jump set_best ~ s > best_satur;
        jump update   ~ u < best_u_deg;

        lab set_best;

        lab update;
        put i = i + 1;
        jump loop;
    lab end;
}
