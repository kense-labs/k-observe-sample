import std;
import observe_sample from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let ids = ["10000000000000000000000000000000", "10000000000000003fffffffffffffff", "10000000000000004000000000000000", "10000000000000007fffffffffffffff", "10000000000000008000000000000000", "1000000000000000ffffffffffffffff", "00000000000000000000000000000000", "bad"];
    let rates = [-1, 0, 250000, 500000, 1000000, 1000001]; let roots = [0, 0, 2, 4, 6, 0]; var k = 0;
    for a in 8 { for b in 6 { for p in 5 {
        let valid = a < 6 && b >= 1 && b <= 4 && p >= 1 && p <= 3;
        let want = valid && (p == 3 || (p == 1 && a < roots[b]));
        var selected = false; let rc = observe_sample::choose_sample(ids[a], rates[b], p - 2, selected);
        var s = observe_sample::Sampler { rate: rates[b], .. }; var accepted = true; let status = observe_sample::submit(s, 7, ids[a], p - 2, accepted);
        law(k, want, selected, rc == status && (rc == 0) == valid && s.n == (if want { 1 } else { 0 }) && s.filtered == (if valid && !want { 1 } else { 0 }) && s.invalid == (if valid { 0 } else { 1 }) && accepted == (!valid || want)); k += 1;
    } } }
}
