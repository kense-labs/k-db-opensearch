namespace db_opensearch;

import std;
import .internal.db_opensearch_core;

struct SearchIndex {
    max_window: i64     = 10,
    count:      i64     = 0,
    doc_id:     i64[16] = [0; 16],
    score:      i64[16] = [0; 16],
}

struct QueryPage {
    ok:         bool = false,
    rc:         i64  = 0,
    req_id:     i64  = 0,
    total_hits: i64  = 0,
    page_hits:  i64  = 0,
}

inline fn opensearch_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request id"; }
    return "result window exceeded or invalid page";
}

inline fn add_doc(idx: SearchIndex&, id: i64, score: i64) -> bool {
    if idx.count >= 16 || id <= 0 || score < 0 { return false; }
    let i = idx.count;
    idx.doc_id[(i) & 15] = id;
    idx.score[(i) & 15] = score;
    idx.count = i + 1;
    return true;
}

inline fn query_index(idx: SearchIndex&, req_id: i64, min_score: i64, from_off: i64, size: i64) -> QueryPage {
    if req_id <= 0 {
        return QueryPage { ok: false, rc: 1, req_id: req_id, total_hits: 0, page_hits: 0 };
    }
    if size <= 0 || from_off < 0 || from_off + size > idx.max_window {
        return QueryPage { ok: false, rc: 2, req_id: req_id, total_hits: 0, page_hits: 0 };
    }
    var hits: i64 = 0;
    for i in 0..idx.count {
        if idx.score[(i) & 15] >= min_score { hits += 1; }
    }
    let page = db_opensearch_core::page_slice_count(hits, from_off, size);
    return QueryPage { ok: true, rc: 0, req_id: req_id, total_hits: hits, page_hits: page };
}
