import std;
import os_info from "..";
import os;
fn main() {
    var snapshot = os_info::Platform { .. };
    assert(os_info::platform_info(false, snapshot) == 0 && snapshot.host.len == 0);
    var system = str(""); var arch = str(""); assert(host_os(system) && host_arch(arch));
    assert(snapshot.system[..] == system[..] && snapshot.arch[..] == arch[..]);
    var host = str(""); let available = hostname(host) && host.len > 0; var second = os_info::Platform { .. };
    let rc = os_info::platform_info(true, second);
    if available { assert(rc == 0 && second.host[..] == host[..]); } else { assert(rc == 2); }
    let err = os_info::snapshot("", "mock", "", false, snapshot); assert(os_info::info_diagnostic(err) == "platform unavailable" && snapshot.arch[..] == arch[..]);
    assert(os_info::platform_info(false, snapshot) == 0 && snapshot.host.len == 0);
    print("E2E OK");
}
