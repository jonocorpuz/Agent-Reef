import Darwin

nonisolated enum RunningProcess {
    /// A process starts shortly before its session does. This allows for rounding and small clock changes.
    private static let startTolerance = 5.0

    /// Whether the process that wrote a session file is still there.
    /// Process ids get reused, so it must also have started before its session did.
    static func exists(_ pid: pid_t, sessionStartedAt: Double?) -> Bool {
        guard pid > 0, let process = lookUp(pid), !isExiting(process) else { return false }
        guard let sessionStartedAt else { return true }
        return Double(process.p_starttime.tv_sec) <= sessionStartedAt + startTolerance
    }

    private static func lookUp(_ pid: pid_t) -> extern_proc? {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var query = [CTL_KERN, KERN_PROC, KERN_PROC_PID, pid]
        guard sysctl(&query, u_int(query.count), &info, &size, nil, 0) == 0, size > 0 else { return nil }
        return info.kp_proc
    }

    /// A process that has quit stays listed until its parent takes notice.
    private static func isExiting(_ process: extern_proc) -> Bool {
        Int32(process.p_stat) == SZOMB || process.p_flag & P_WEXIT != 0
    }
}
