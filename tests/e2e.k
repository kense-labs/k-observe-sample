import std;
import observe_sample from "..";
fn main() {
    let id = "10000000000000008000000000000000"; var b = true;
    assert(observe_sample::choose_sample(id, 500000, -1, b) == 0 && !b);
    assert(observe_sample::choose_sample(id, 500001, -1, b) == 0 && b);
    assert(observe_sample::choose_sample("10000000000000007fffffffffffffff", 500000, -1, b) == 0 && b);
    assert(observe_sample::choose_sample("00000000000000000000000000000000", 1000000, 1, b) == 2 && b);
    var q = observe_sample::Sampler { rate: 500000, .. }; var r = observe_sample::Sampler { rate: 1000000, .. }; var event = observe_sample::Event { .. };
    for i in 8192 {
        let rc = observe_sample::submit(q, i, id, i % 2, b);
        if i % 2 == 0 { assert(rc == 0 && !b); } else if i < 64 { assert(rc == 0 && b); } else { assert(rc == 3); }
        if i == 1 { assert(observe_sample::start(q, event) && event.at == 1); }
    }
    assert(q.filtered == 4096 && q.n == 32 && q.dropped == 4064 && !observe_sample::close(q));
    assert(observe_sample::ack(q, false) && !observe_sample::ack(q, true) && observe_sample::submit(q, 9000, id, 1, b) == 4);
    assert(observe_sample::submit(r, -1, id, 1, b) == 1 && observe_sample::submit(r, 99, id, -1, b) == 0 && b && r.invalid == 1);
    for i in 32 { assert(observe_sample::start(q, event) && event.at == 2 * i + 1 && event.trace[..] == id && observe_sample::ack(q, true)); }
    assert(observe_sample::close(q) && q.retries == 1 && q.sent == 32 && q.dropped == 4065 && q.invalid == 0);
    assert(observe_sample::start(r, event) && event.at == 99 && observe_sample::ack(r, true) && observe_sample::close(r));
    assert(observe_sample::sample_diagnostic(3) == "queue full"); print("E2E OK");
}
