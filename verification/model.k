import std;
import db_opensearch from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx_store = db_opensearch::SearchIndex { max_window: 4, .. };
    db_opensearch::add_doc(idx_store, 1, 1);
    db_opensearch::add_doc(idx_store, 2, 2);
    db_opensearch::add_doc(idx_store, 3, 3);
    var i: i64 = 0;
    for from_off in 0..4 {
        for size in 0..4 {
            for min_s in 1..4 {
                let exp = size > 0 && (from_off + size) <= 4;
                let total = 4 - min_s;
                let rem = if from_off >= total { 0 } else { total - from_off };
                let want_p = if rem < size { rem } else { size };
                let r = db_opensearch::query_index(idx_store, 7, min_s, from_off, size);
                let post = if exp {
                    r.rc == 0 && r.req_id == 7 && r.total_hits == total && r.page_hits == want_p
                } else {
                    r.rc > 0 && r.req_id == 7 && r.page_hits == 0
                };
                law(i, exp, r.ok, post);
                i += 1;
            }
        }
    }
}
