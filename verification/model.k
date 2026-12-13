import std;
import os_info from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for sys in ["", "linux", "macos", "windows"] { for arch in ["", "x86_64", "arm64"] { for host in ["", "local", "remote"] { for requested in [false, true] {
        var p = os_info::Platform { system: "prior", .. };
        let rc = os_info::snapshot(sys, arch, host, requested, p);
        let ok = sys != "" && arch != "" && (!requested || host != "");
        law(k, ok, rc == 0, if ok { p.system[..] == sys && p.arch[..] == arch && p.host[..] == (if requested { host } else { "" }) } else { p.system[..] == "prior" }); k += 1;
    } } } }

    // 72..103 (32): reexec register/duplicate/bad-name/lookup
    let rnames: const u8[:][] = ["k3s-server", "k3s-agent", "bad/name", ""];
    for ni in 4 {
        for dup in 2 {
            for hid in [1, 0] {
                for pref in 2 {
                    var tbl = os_info::ReexecTable { .. };
                    if dup == 1 { assert(os_info::reexec_register(tbl, "k3s-server", 9)); }
                    let ok = os_info::reexec_register(tbl, rnames[ni], hid);
                    let want = ni < 2 && hid > 0 && !(dup == 1 && ni == 0);
                    let arg0: u8[>..] = if pref == 1 { str("/usr/bin/", rnames[ni]) } else { str(rnames[ni]) };
                    let found = os_info::reexec_lookup(tbl, arg0[..]);
                    let post = if ok { found == hid } else if dup == 1 && ni == 0 { found == 9 } else { found == -1 };
                    law(k, want, ok, post); k += 1;
                }
            }
        }
    }

    // 104..135 (32): proctitle_redact (secret scrubbing for =form & split form + max_len + NUL reject)
    let flags: const u8[:][] = ["--token", "--agent-token", "--datastore-endpoint", "--bind-address"];
    for fi in 4 {
        for eq_form in 2 {
            for trunc in 2 {
                for bad_nul in 2 {
                    var out = str("keep");
                    let lim: i64 = if trunc == 1 { 12 } else { 256 };
                    let secret = "SECRET999";
                    var ok = false;
                    if bad_nul == 1 {
                        let av: const u8[:][] = ["k3s", "a\x00b"];
                        ok = os_info::proctitle_redact(av, lim, out);
                    } else if eq_form == 1 {
                        let farg = str(flags[fi], "=", secret);
                        let av: const u8[:][] = ["k3s", farg[..]];
                        ok = os_info::proctitle_redact(av, lim, out);
                    } else {
                        let av: const u8[:][] = ["k3s", flags[fi], secret];
                        ok = os_info::proctitle_redact(av, lim, out);
                    }
                    let want = bad_nul == 0;
                    let is_sec = fi < 3;
                    let post = if ok {
                        out.len <= lim && (!is_sec || find(out[..], secret) < 0)
                    } else { out[..] == "keep" };
                    law(k, want, ok, post); k += 1;
                }
            }
        }
    }

    // 136..167 (32): POSIX signal/errno/mode_safe
    let modes: i32[8]        = [384, 448, 416, 420, 436, 438, -1, 5000];
    let sigs:  const u8[:][] = ["SIGTERM", "BADSIG"];
    for mi in 8 {
        for priv in 2 {
            for si in 2 {
                let ok_m = os_info::posix_mode_safe(modes[mi], priv == 1);
                let ok_s = os_info::posix_signal_num(sigs[si]) > 0;
                let want_m = if mi >= 6 { false } else if mi == 5 { false } else if priv == 1 { mi < 2 } else { true };
                let ok = ok_m && ok_s;
                let want = want_m && si == 0;
                law(k, want, ok, os_info::posix_errno_name(22) == "EINVAL"); k += 1;
            }
        }
    }
}
