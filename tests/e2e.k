import std;
import db_opensearch from "..";

fn main() {
    var idx = db_opensearch::SearchIndex { max_window: 5, .. };
    assert(db_opensearch::add_doc(idx, 1, 10));
    assert(db_opensearch::add_doc(idx, 2, 20));
    assert(db_opensearch::add_doc(idx, 3, 5));

    let p = db_opensearch::query_index(idx, 101, 10, 1, 2);
    assert(p.ok && p.req_id == 101 && p.total_hits == 2 && p.page_hits == 1);

    let bad = db_opensearch::query_index(idx, 102, 10, 4, 2);
    assert(!bad.ok && bad.rc == 2 && bad.req_id == 102);
    assert(db_opensearch::opensearch_diagnostic(bad.rc) == "result window exceeded or invalid page");

    let empty = db_opensearch::query_index(idx, 103, 99, 0, 2);
    assert(empty.ok && empty.total_hits == 0 && empty.page_hits == 0);
    // edge coverage
    let inv = db_opensearch::query_index(idx, 0, 10, 0, 2);
    assert(!inv.ok && inv.rc == 1 && db_opensearch::opensearch_diagnostic(inv.rc) == "invalid request id");
    print("E2E OK");
}
