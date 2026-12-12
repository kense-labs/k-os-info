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
