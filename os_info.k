namespace os_info;
import std;
import os;
struct Platform { system: u8[..64] = "", arch: u8[..64] = "", host: u8[..255] = "" }
fn info_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "platform unavailable"; } return "hostname unavailable";
}
fn snapshot(system: const u8[:], arch: const u8[:], host: const u8[:], include_host: bool, out: Platform&) -> i64 {
    if system.len == 0 || arch.len == 0 || system.len > 64 || arch.len > 64 || contains(system, 0) || contains(arch, 0) { return 1; }
    if include_host && (host.len == 0 || host.len > 255 || contains(host, 0)) { return 2; }
    out = Platform { system, arch, if include_host { host } else { "" } }; return 0;
}
fn platform_info(include_host: bool, out: Platform&) -> i64 {
    var system = str(""); var arch = str(""); var host = str("");
    if !host_os(system) || !host_arch(arch) { return 1; }
    if include_host && !hostname(host) { return 2; }
    return snapshot(system, arch, host, include_host, out);
}

// ---- moby/sys/reexec, erikdubbelboer/gspt, golang.org/x/sys ----

struct ReexecTable {
    names: u8[..64][32] = [""; 32],
    ids:   i64[32]      = [0; 32],
    count: i64          = 0,
}

fn reexec_name_valid(name: const u8[:]) -> bool {
    if name.len == 0 || name.len > 64 { return false; }
    for c in name {
        if c <= 32 || c >= 127 || c == '/' || c == '\\' { return false; }
    }
    return true;
}

fn reexec_register(tbl: ReexecTable&, name: const u8[:], handler_id: i64) -> bool {
    if !reexec_name_valid(name) || handler_id <= 0 || tbl.count >= 32 { return false; }
    for i in tbl.count {
        if tbl.names[i][..] == name { return false; }
    }
    tbl.names[tbl.count] = name;
    tbl.ids[tbl.count] = handler_id;
    tbl.count += 1;
    return true;
}

fn reexec_lookup(tbl: const ReexecTable&, argv0: const u8[:]) -> i64 {
    if argv0.len == 0 || contains(argv0, 0) { return -1; }
    var base: i64 = 0;
    for i in argv0.len {
        if argv0[i] == '/' { base = i + 1; }
    }
    let leaf = argv0[base..];
    if !reexec_name_valid(leaf) { return -1; }
    for i in tbl.count {
        if tbl.names[i][..] == leaf { return tbl.ids[i]; }
    }
    return -1;
}

fn is_secret_flag(k: const u8[:]) -> bool {
    return k == "--token" || k == "-t" || k == "--agent-token" || k == "--datastore-endpoint" || k == "--etcd-s3-secret-key" || k == "--etcd-s3-access-key";
}

fn proctitle_redact(argv: const u8[:][:], max_len: i64, out: u8[>..]&) -> bool {
    if argv.len == 0 || max_len < 1 || max_len > 4096 { return false; }
    var tmp: u8[>..] = [];
    var redact_next = false;
    for i in argv.len {
        let arg = argv[i];
        if contains(arg, 0) { return false; }
        if i > 0 { tmp.push(' '); }
        if redact_next {
            tmp.append("[REDACTED]");
            redact_next = false;
            continue;
        }
        if is_secret_flag(arg) {
            tmp.append(arg);
            redact_next = true;
            continue;
        }
        let eq = find(arg, "=");
        if eq > 0 {
            let k = arg[..eq];
            if is_secret_flag(k) { tmp.append(k); tmp.append("=[REDACTED]"); continue; }
        }
        for c in arg {
            if c == '\n' || c == '\r' { tmp.push(' '); } else { tmp.push(c); }
        }
    }
    out.clear();
    let keep = if tmp.len > max_len { max_len } else { tmp.len };
    out.append(tmp[..keep]);
    return true;
}

fn posix_signal_num(name: const u8[:]) -> i32 {
    if name == "SIGHUP" { return 1; }
    if name == "SIGINT" { return 2; }
    if name == "SIGQUIT" { return 3; }
    if name == "SIGKILL" { return 9; }
    if name == "SIGUSR1" { return 10; }
    if name == "SIGUSR2" { return 12; }
    if name == "SIGTERM" { return 15; }
    return -1;
}

fn posix_errno_name(code: i32) -> const u8[:] {
    if code == 0 { return "OK"; }
    if code == 1 { return "EPERM"; }
    if code == 2 { return "ENOENT"; }
    if code == 11 { return "EAGAIN"; }
    if code == 13 { return "EACCES"; }
    if code == 17 { return "EEXIST"; }
    if code == 22 { return "EINVAL"; }
    if code == 28 { return "ENOSPC"; }
    return "EUNKNOWN";
}

fn posix_mode_safe(mode: i32, require_private: bool) -> bool {
    if mode < 0 || mode > 4095 { return false; }
    if (mode & 2) != 0 { return false; }
    if require_private && (mode & 63) != 0 { return false; }
    return true;
}
