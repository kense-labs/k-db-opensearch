namespace db_opensearch_core;

import std;

inline fn page_slice_count(total_hits: i64, from_off: i64, size: i64) -> i64 {
    if from_off >= total_hits { return 0; }
    let rem = total_hits - from_off;
    return if rem < size { rem } else { size };
}
