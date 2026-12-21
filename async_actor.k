namespace async_actor;
import std;
import .internal.async_actor_core;

struct Actor {
    alive:     bool    = true,
    cap:       i64     = 8,
    head:      i64     = 0,
    tail:      i64     = 0,
    queued:    i64     = 0,
    processed: i64     = 0,
    acc:       i64     = 0,
    mailbox:   i64[16] = [0; 16],
}

inline fn actor_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "actor stopped"; }
    if rc == 2 { return "actor mailbox full"; }
    return "actor mailbox empty";
}

inline fn send_message(a: Actor&, msg: i64) -> i64 {
    if !a.alive { return 1; }
    if a.cap < 1 || a.cap > 16 || a.queued >= a.cap { return 2; }
    a.mailbox[(a.tail) & 15] = msg;
    a.tail = async_actor_core::ring_step(a.tail, a.cap);
    a.queued += 1;
    return 0;
}

inline fn step_one(a: Actor&) -> i64 {
    if a.queued == 0 { return 3; }
    let msg = a.mailbox[(a.head) & 15];
    a.head = async_actor_core::ring_step(a.head, a.cap);
    a.queued -= 1;
    a.acc += msg;
    a.processed += 1;
    return 0;
}

inline fn stop_actor(a: Actor&) {
    a.alive = false;
}

inline fn drain_mailbox(a: Actor&) -> i64 {
    var count: i64 = 0;
    while a.queued > 0 {
        let msg = a.mailbox[(a.head) & 15];
        a.head = async_actor_core::ring_step(a.head, a.cap);
        a.queued -= 1;
        a.acc += msg;
        a.processed += 1;
        count += 1;
    }
    return count;
}

inline fn mailbox_len(a: Actor&) -> i64 { return a.queued; }
inline fn is_alive(a: Actor&) -> bool { return a.alive; }

inline fn restart_actor(a: Actor&) {
    a.alive = true;
    a.head = 0;
    a.tail = 0;
    a.queued = 0;
    a.processed = 0;
    a.acc = 0;
}
