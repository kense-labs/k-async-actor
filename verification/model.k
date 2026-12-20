import std;
import async_actor from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for alive in 0..2 {
        for cap in 1..4 {
            for pre in 0..4 {
                let n = if pre > cap { cap } else { pre };
                var a = async_actor::Actor { alive: true, cap: cap, .. };
                for i in n { let _ = async_actor::send_message(a, i + 1); }
                if alive == 0 { async_actor::stop_actor(a); }
                let want = alive == 1 && n < cap;
                let rc = async_actor::send_message(a, 42);
                var ok = true;
                if want {
                    if rc != 0 || a.queued != n + 1 { ok = false; }
                } else {
                    if rc == 0 || a.queued != n { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
}
