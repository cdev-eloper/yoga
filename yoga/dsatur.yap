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
// YOU HAVE TO FREE YOGA::Coloring::COLORS, precolored AND g YOURSELF!
fn YOGA::DSatur(g, limit)
{
    put precolored = Dyn::Create();

    put result = YOGA::DSaturPreColored(g, limit, precolored);

    Dyn::Void(precolored);

    return result;
}

// precolored is a dyn with the following structure:
// NODE1, COLOR1, NODE2, COLOR2, ..., NODEN, COLORN
//
// Returns a YOGA::Coloring
// limit is the upper bound for the amount of colors. Do not use very big numbers!
//
// YOU HAVE TO FREE YOGA::Coloring::COLORS, precolored AND g YOURSELF!
fn YOGA::DSaturPreColored(g, limit, precolored)
{
    return YOGA::DSaturPreColoredTest(g, limit, precolored, Bool::FALSE);
}

// Has option for printing for unit tests.
fn YOGA::DSaturPreColoredTest(g, limit, precolored, do_test)
{
    static YOGA::Coloring ~ result;

    YOGA::Local::CheckPointer(g);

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

    jump start_skip_test ~ Bool::Not(do_test);
        YOGA::DSaturPreColoredTest::PrintState(g, colors, satur, u_deg, uncol);
    lab start_skip_test;

    put step = 0;
    lab loop;
        jump possible ~ size == step;

        put size_cur = size - step;

        put best  = YOGA::Local::DSBestCandidate(g, satur, u_deg, uncol, step);
        put node  = uncol.best;


        put new_color = YOGA::DSatur::FindColor(g, node, colors, buff, limit);

        // Coloring the node.
        // 1. Remove from uncolored.
        YOGA::Local::UnorderedDelete(uncol, size_cur, best);

        // 2. Set the new color.
        put colors.node = new_color;

        // 3. Saturation Degree for all Neighbors
        YOGA::DSatur::UpdateSaturAllNeighbors(g, node, colors, buff, limit,
                                              satur);

        // 4. Decrease u_deg by 1 for all Neighbors
        YOGA::DSatur::UpdateUDeg(g, node, u_deg);

        jump skip_test ~ Bool::Not(do_test);
            print("Best node: %d\n", [node]);
            print("Chosen color: %d\n", [new_color]);
            YOGA::DSaturPreColoredTest::PrintState(g, colors, satur, u_deg, uncol);
        lab skip_test;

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

fn YOGA::DSaturPreColoredTest::PrintState(g, colors, satur, u_deg, uncol)
{
    put g_size = g.(YOGA::Graph::NODE_AMOUNT);

    print("\nColors\n");
    print_arr(colors, g_size);
    print("\n");

    print("Saturation degrees\n");
    print_arr(satur, g_size);
    print("\n");

    print("Degrees in uncolored subgraph\n");
    print_arr(u_deg, g_size);
    print("\n");

    print("Uncolored\n");
    print_arr(uncol, g_size);
    print("\n");
}

fn YOGA::DSatur::UpdateUDeg(g, node, u_deg)
{
    put all_neighbors = g.(YOGA::Graph::NEIGHBORS);
    put neighbors     = all_neighbors.node;

    put ptr = Dyn::Ptr(neighbors);

    put loop_neighbors_i    = 0;
    put loop_neighbors_size = Dyn::Size(neighbors);
    lab loop_neighbors;
        jump loop_neighbors_end ~ loop_neighbors_i == loop_neighbors_size;

        put n = ptr.loop_neighbors_i;

        put u_deg.n = (u_deg.n) - 1;
        put loop_neighbors_i = loop_neighbors_i + 1;

        jump loop_neighbors;
    lab loop_neighbors_end;
}


fn YOGA::DSatur::UpdateSaturAllNeighbors(g, node, colors, buff, limit, satur)
{
    put all_neighbors = g.(YOGA::Graph::NEIGHBORS);
    put neighbors     = all_neighbors.node;

    put ptr = Dyn::Ptr(neighbors);

    put loop_neighbors_i    = 0;
    put loop_neighbors_size = Dyn::Size(neighbors);
    lab loop_neighbors;
        jump loop_neighbors_end ~ loop_neighbors_i == loop_neighbors_size;

        put n = ptr.loop_neighbors_i;

        YOGA::DSatur::UpdateSatur(g, n, colors, buff, limit, satur);
        put loop_neighbors_i = loop_neighbors_i + 1;

        jump loop_neighbors;
    lab loop_neighbors_end;
}

fn YOGA::DSatur::UpdateSatur(g, node, colors, buff, limit, satur)
{
    YOGA::DSatur::BuffWriteUsed(g, colors, buff, node, limit);

    put s = 0;

    put buff_count_i    = 0;
    put buff_count_size = limit;
    lab buff_count;
        jump buff_count_end ~ buff_count_i == buff_count_size;

        put s = s + (buff.buff_count_i);

        put buff_count_i = buff_count_i + 1;

        jump buff_count;
    lab buff_count_end;

    put satur.node = s;
}

fn YOGA::DSatur::AddPreColored(precolored, )
{
    put p_size = Dyn::Size(precolored);
    put p_ptr  = Dyn::Ptr( precolored);

    put add_col_i    = 0;
    put add_col_size = p_size;
    lab add_col;
        jump add_col_end ~ add_col_i == add_col_size;

        put node = p_ptr.(add_col_i + 0);
        put col  = p_ptr.(add_col_i + 1);




        put add_col_i = add_col_i + 2;

        jump add_col;
    lab add_col_end;
}

// Writes the used colors as 1 and unused as 0 into buff.
fn YOGA::DSatur::BuffWriteUsed(g, colors, buff, node, limit)
{
    put n_list    = g.YOGA::Graph::NEIGHBORS;
    put neighbors = n_list.node;

    put ptr  = Dyn::Ptr( neighbors);
    put size = Dyn::Size(neighbors);

    // Set all colors as unused.
    Mem::Set(buff, 0, limit);

    put set_col_i    = 0;
    put set_col_size = size;
    lab set_col;
        jump set_col_end ~ set_col_i == set_col_size;

        put n_i   = ptr.set_col_i;  // Get the neighbor of node.
        put n_col = colors.n_i;     // Get its color.

        // If uncolored, skip.
        jump set_col_update ~ n_col == 0;

        // Now the color is set as used.
        put buff.(n_col - 1) = 1;

        lab set_col_update;
        put set_col_i = set_col_i + 1;

        jump set_col;
    lab set_col_end;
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

    YOGA::DSatur::BuffWriteUsed(g, colors, buff, node, limit);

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
    put best_satur = 0;
    put best_u_deg = 0;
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
            put best_u_deg = u;

        lab update;
            put i = i + 1;
        jump loop;
    lab end;

    return best;
}
