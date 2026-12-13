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

    // reexec, proctitle redaction, and POSIX sys constants
    var rt = os_info::ReexecTable { .. };
    assert(os_info::reexec_register(rt, "k3s-server", 101));
    assert(!os_info::reexec_register(rt, "k3s-server", 102));
    assert(os_info::reexec_lookup(rt, "/usr/local/bin/k3s-server") == 101);
    assert(os_info::reexec_lookup(rt, "/usr/local/bin/unknown") == -1);

    var title = str("");
    let argv: const u8[:][] = ["k3s", "server", "--token=K10supersecret", "--datastore-endpoint", "postgres://user:pass@db/k3s"];
    assert(os_info::proctitle_redact(argv, 256, title));
    assert(find(title[..], "K10supersecret") < 0 && find(title[..], "pass@db") < 0);
    assert(title[..] == "k3s server --token=[REDACTED] --datastore-endpoint [REDACTED]");

    assert(os_info::posix_signal_num("SIGTERM") == 15 && os_info::posix_signal_num("BAD") == -1);
    assert(os_info::posix_errno_name(13) == "EACCES");
    assert(os_info::posix_mode_safe(384, true) && !os_info::posix_mode_safe(420, true) && os_info::posix_mode_safe(420, false) && !os_info::posix_mode_safe(438, false));
    print("E2E OK");
}
