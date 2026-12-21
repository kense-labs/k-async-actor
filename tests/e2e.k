import std;
import async_actor from "..";

fn main() {
    var a = async_actor::Actor { cap: 2, .. };
    // 01: send two messages, overflow rejected, step processes FIFO
    assert(async_actor::send_message(a, 5) == 0);
    assert(async_actor::send_message(a, 7) == 0);
    let rc_full = async_actor::send_message(a, 9);
    assert(rc_full == 2 && async_actor::actor_diagnostic(rc_full) == "actor mailbox full");
    assert(async_actor::step_one(a) == 0 && a.acc == 5 && a.processed == 1);
    assert(async_actor::step_one(a) == 0 && a.acc == 12 && a.processed == 2);

    // 02: stopped actor rejects send
    async_actor::stop_actor(a);
    let rc_st = async_actor::send_message(a, 1);
    assert(rc_st == 1 && async_actor::actor_diagnostic(rc_st) == "actor stopped");

    // 03: step on empty returns 3
    assert(async_actor::step_one(a) == 3);

    // 04: empty mailbox & ok diagnostics
    assert(async_actor::actor_diagnostic(3) == "actor mailbox empty");
    assert(async_actor::actor_diagnostic(0) == "ok");

    // 05: restart, mailbox_len, is_alive, drain_mailbox
    assert(!async_actor::is_alive(a));
    async_actor::restart_actor(a);
    assert(async_actor::is_alive(a) && async_actor::mailbox_len(a) == 0);
    assert(async_actor::send_message(a, 10) == 0 && async_actor::send_message(a, 20) == 0);
    assert(async_actor::mailbox_len(a) == 2 && async_actor::drain_mailbox(a) == 2 && a.acc == 30 && a.processed == 2);
    print("E2E OK");
}
