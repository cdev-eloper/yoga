use "yoga/graph.yap"
use "yoga/dsatur.yap"
use "lib/debug.yap"

// YOU HAVE TO FREE YOGA::Coloring::COLORS YOURSELF!
// Even if a coloring is not possible!
seq YOGA::Coloring
{
    POSSIBLE,       // uint64
    COLORS          // uint64*
}
