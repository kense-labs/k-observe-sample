namespace observe_sample;
import std;
struct Event { at: i64 = 0, trace: u8[..32] = "", }
struct Sampler { rate: i64 = 0, items: Event[32] = [Event { .. }; 32], n: i64 = 0, head: i64 = 0, busy: bool = false, closed: bool = false, filtered: i64 = 0, dropped: i64 = 0, sent: i64 = 0, retries: i64 = 0, invalid: i64 = 0, }
inline fn sample_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid configuration or timestamp"; } if rc == 2 { return "invalid trace ID"; } if rc == 3 { return "queue full"; } return "closed";
}
// Parent -1 is a root. Otherwise 0/1 carries the parent's sampled bit.
inline fn choose_sample(trace: const u8[:], rate: i64, parent: i64, out: bool&) -> i64 {
    if rate < 0 || rate > 1000000 || parent < -1 || parent > 1 { return 1; }
    if trace.len != 32 { return 2; }
    var x: u64 = 0; var nonzero = false;
    for i in trace.len { let c = trace[i]; var v = 0;
        if c >= 48 && c <= 57 { v = c - 48; } else if c >= 97 && c <= 102 { v = c - 87; } else { return 2; }
        if v != 0 { nonzero = true; } if i >= 16 { x = (x << 4) | (v as u64); }
    }
    if !nonzero { return 2; }
    if parent >= 0 { out = parent == 1; return 0; }
    if rate == 1000000 { out = true; return 0; }
    let threshold = ((rate as f64) / 1000000.0 * 9223372036854775808.0) as u64;
    out = (x >> 1) < threshold; return 0;
}
inline fn submit(s: Sampler&, at: i64, trace: const u8[:], parent: i64, selected: bool&) -> i64 {
    if s.closed { s.dropped += 1; return 4; } if at < 0 { s.invalid += 1; return 1; }
    var ok = false; let rc = choose_sample(trace, s.rate, parent, ok); if rc != 0 { s.invalid += 1; return rc; }
    if !ok { s.filtered += 1; selected = false; return 0; }
    if s.n == 32 { s.dropped += 1; return 3; }
    s.items[(s.head + s.n) % 32] = Event { at, trace }; s.n += 1; selected = true; return 0;
}
fn start(s: Sampler&, out: Event&) -> bool {
    if s.n == 0 || s.busy { return false; } s.busy = true; out = s.items[s.head]; return true;
}
fn ack(s: Sampler&, ok: bool) -> bool {
    if !s.busy { return false; } s.busy = false; if !ok { s.retries += 1; return true; }
    s.items[s.head] = Event { .. }; s.head = (s.head + 1) % 32; s.n -= 1; s.sent += 1; return true;
}
inline fn close(s: Sampler&) -> bool { s.closed = true; return s.n == 0; }
