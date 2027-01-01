import Darwin

struct CPUUsageSampler {
    typealias Ticks = (user: UInt32, system: UInt32, idle: UInt32, nice: UInt32)
    typealias Usage = (system: Double, user: Double, idle: Double, nice: Double)

    private static let host = mach_host_self()
    private var previous: Ticks?

    mutating func sample() -> Usage? {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.size / MemoryLayout<integer_t>.size)
        let expectedCount = count
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(expectedCount)) {
                host_statistics(Self.host, HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard result == KERN_SUCCESS, count == expectedCount else {
            return sample(ticks: nil)
        }
        return sample(ticks: info.cpu_ticks)
    }

    mutating func sample(ticks: Ticks?) -> Usage? {
        let baseline = previous
        previous = ticks
        guard let ticks = ticks, let baseline = baseline else {
            return nil
        }

        // Mach exposes 32-bit unsigned counters that roll over independently.
        let user = Double(ticks.user &- baseline.user)
        let system = Double(ticks.system &- baseline.system)
        let idle = Double(ticks.idle &- baseline.idle)
        let nice = Double(ticks.nice &- baseline.nice)
        let total = user + system + idle + nice
        guard total > 0 else {
            return nil
        }

        return (system / total * 100, user / total * 100, idle / total * 100, nice / total * 100)
    }
}
