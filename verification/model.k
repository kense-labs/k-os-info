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
}
