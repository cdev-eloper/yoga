use "yoga/yoga.yap"

fn YOGA::Local::UnorderedDelete(arr, size, index)
{
    YOGA::Local::CheckPointer(arr);
    jump done ~ index == size - 1;

    put arr.index = arr.(size - 1);

    lab done;
}

// Returns a YOGA::Coloring
// limit is the upper bound for the amount of colors. Do not use very big numbers!
//
// YOU HAVE TO FREE YOGA::Coloring::COLORS YOURSELF!
fn YOGA::DSatur(g, limit)
{
    static YOGA::Coloring ~ result;

    YOGA::Local::CheckPointer(g);
    // YOGA::Local::CheckDegrees(g);

    put size  = g.YOGA::Graph::NODE_AMOUNT;
    put d_arr = g.YOGA::Graph::DEGREE;
    put neigh = g.YOGA::Graph::NEIGHBORS;

    // The coloring's colors
    put colors = Chunk::New(size);
    Mem::Set(colors, 0, size); // Color 0 means uncolored

    // Saturation degrees
    put satur = Chunk::New(size);
    Mem::Set(satur, 0, size);

    // Degrees of the nodes in the uncolored subgraph
    put u_deg = Chunk::New(size);
    Mem::CpyF(u_deg, d_arr, size);

    // Array of uncolored nodes
    put uncol = Chunk::New(size);

    // Fill uncol with all ids
    put fill_uncol_i    = 0;
    put fill_uncol_size = size;
    lab fill_uncol;
        jump fill_uncol_end ~ fill_uncol_i == fill_uncol_size;

        put uncol.fill_uncol_i = fill_uncol_i;
        put fill_uncol_i   = fill_uncol_i + 1;

        jump fill_uncol;
    lab fill_uncol_end;

    // Buffer for color operations
    put buff = Chunk::New(limit);


    put step = 0;
    lab loop;
        jump possible ~ size == step;

        put size_cur = size - step;

        put best  = YOGA::Local::DSBestCandidate(g, satur, u_deg, uncol, step);
        put node  = uncol.best;

        YOGA::Local::UnorderedDelete(uncol, size_cur, best);

        put new_color = YOGA::DSatur::FindColor(g, node, colors, buff, limit);
        put colors.node = new_color;

        jump impossible ~ new_color == 0;

        put step = step + 1;
        jump loop;
    lab impossible;
        put result.YOGA::Coloring::POSSIBLE = Bool::FALSE;
        jump end;

    lab possible;
        put result.YOGA::Coloring::POSSIBLE = Bool::TRUE;
        jump end;

    lab end;
        Chunk::Void(satur);
        Chunk::Void(u_deg);
        Chunk::Void(uncol);
        Chunk::Void(buff );

        put result.YOGA::Coloring::COLORS = colors;

    return result;
}

// Returns a possible color for a node.
// Returns 0 if none possible.
fn YOGA::DSatur::FindColor(g, node, colors, buff, limit)
{
    put n_list    = g.YOGA::Graph::NEIGHBORS;
    put neighbors = n_list.node;

    // Write possible colors to color buffer array.
    put ptr  = Dyn::Ptr( neighbors);
    put size = Dyn::Size(neighbors);

    // Set all colors as possible.
    Mem::Set(buff, 0, limit);


    put set_col_i    = 0;
    put set_col_size = size;
    lab set_col;
        jump set_col_end ~ set_col_i == set_col_size;

        put n_i   = ptr.set_col_i;  // Get the neighbor of node.
        put n_col = colors.n_i;     // Get its color.

        // If uncolored, skip.
        jump set_col_update ~ n_col == 0;

        // Now the color is set as impossible.
        put buff.(n_col - 1) = Bool::TRUE;

        lab set_col_update;
        put set_col_i = set_col_i + 1;

        jump set_col;
    lab set_col_end;

    // Return first possible color
    put find_col_i    = 0;
    put find_col_size = limit;
    lab find_col;
        jump find_col_end ~ find_col_i == find_col_size;

        jump find_col_update ~ (buff.find_col_i) == Bool::TRUE;
        return find_col_i + 1;

        lab find_col_update;
        put find_col_i = find_col_i + 1;

        jump find_col;
    lab find_col_end;

    return 0;
}

fn YOGA::Local::DSBestCandidate(g, satur, u_deg, uncol, step)
{
    put best_satur = 0 - 1;
    put best_u_deg = 0 - 1;
    put best       = 0;

    put graph_size = g.YOGA::Graph::NODE_AMOUNT;

    // Loop over all uncolored nodes
    put size = graph_size - step;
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
        put best       = i;
        put best_satur = s;
        put best_u_deg = s;

        lab update;
        put i = i + 1;
        jump loop;
    lab end;

    return i;
}
