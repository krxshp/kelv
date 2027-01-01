import Darwin
import Foundation

enum MemoryPressureLevel: Int, Equatable {
    case unknown = 0
    case normal = 1
    case warning = 2
    case critical = 4

    init(rawLevel: Int32) {
        self = MemoryPressureLevel(rawValue: Int(rawLevel)) ?? .unknown
    }
}

struct MemorySnapshot: Equatable {
    private static let bytesPerGiB = Double(1024 * 1024 * 1024)

    let free: Double
    let active: Double
    let inactive: Double
    let speculative: Double
    let wired: Double
    let compressed: Double
    let appMemory: Double
    let cachedFiles: Double
    let total: Double
    let used: Double
    let available: Double
    let pressureLevel: MemoryPressureLevel

    var usedPercentage: Double? {
        guard total > 0, total.isFinite, used.isFinite else {
            return nil
        }
        return min(max(used / total * 100, 0), 100)
    }

    var availablePercentage: Double? {
        guard total > 0, total.isFinite, available.isFinite else {
            return nil
        }
        return min(max(available / total * 100, 0), 100)
    }

    static func gib(_ bytes: UInt64) -> Double {
        Double(bytes) / bytesPerGiB
    }
}

enum MemoryUsageSampler {
    static func snapshot(
        vmStats: vm_statistics64,
        pageSize: UInt64,
        physicalMemoryBytes: UInt64,
        pressureLevel: MemoryPressureLevel
    ) -> MemorySnapshot {
        let freePages = UInt64(vmStats.free_count)
        let activePages = UInt64(vmStats.active_count)
        let inactivePages = UInt64(vmStats.inactive_count)
        let speculativePages = UInt64(vmStats.speculative_count)
        let wiredPages = UInt64(vmStats.wire_count)
        let compressedPages = UInt64(vmStats.compressor_page_count)
        let internalPages = UInt64(vmStats.internal_page_count)
        let purgeablePages = UInt64(vmStats.purgeable_count)
        let externalPages = UInt64(vmStats.external_page_count)

        let appPages = internalPages >= purgeablePages ? internalPages - purgeablePages : 0
        let cachedPages = externalPages + purgeablePages
        let usedBytes = (appPages + wiredPages + compressedPages) * pageSize
        let fallbackTotalBytes = (freePages + activePages + inactivePages + speculativePages + wiredPages + compressedPages) * pageSize
        let totalBytes = physicalMemoryBytes > 0 ? physicalMemoryBytes : fallbackTotalBytes
        let availableBytes = totalBytes >= usedBytes ? totalBytes - usedBytes : 0

        return MemorySnapshot(
            free: MemorySnapshot.gib(freePages * pageSize),
            active: MemorySnapshot.gib(activePages * pageSize),
            inactive: MemorySnapshot.gib(inactivePages * pageSize),
            speculative: MemorySnapshot.gib(speculativePages * pageSize),
            wired: MemorySnapshot.gib(wiredPages * pageSize),
            compressed: MemorySnapshot.gib(compressedPages * pageSize),
            appMemory: MemorySnapshot.gib(appPages * pageSize),
            cachedFiles: MemorySnapshot.gib(cachedPages * pageSize),
            total: MemorySnapshot.gib(totalBytes),
            used: MemorySnapshot.gib(usedBytes),
            available: MemorySnapshot.gib(availableBytes),
            pressureLevel: pressureLevel
        )
    }

    static func sample() -> MemorySnapshot? {
        let host = mach_host_self()
        var pageSize: vm_size_t = 0
        guard host_page_size(host, &pageSize) == KERN_SUCCESS, pageSize > 0 else {
            return nil
        }

        var vmStats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        let expectedCount = count
        let result = withUnsafeMutablePointer(to: &vmStats) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(expectedCount)) {
                host_statistics64(host, HOST_VM_INFO64, $0, &count)
            }
        }
        guard result == KERN_SUCCESS, count == expectedCount else {
            return nil
        }

        var physicalMemory: UInt64 = 0
        var physicalMemorySize = MemoryLayout<UInt64>.size
        if sysctlbyname("hw.memsize", &physicalMemory, &physicalMemorySize, nil, 0) != 0 {
            physicalMemory = 0
        }

        var pressureRaw: Int32 = 0
        var pressureSize = MemoryLayout<Int32>.size
        let pressure: MemoryPressureLevel
        if sysctlbyname("kern.memorystatus_vm_pressure_level", &pressureRaw, &pressureSize, nil, 0) == 0 {
            pressure = MemoryPressureLevel(rawLevel: pressureRaw)
        } else {
            pressure = .unknown
        }

        return snapshot(
            vmStats: vmStats,
            pageSize: UInt64(pageSize),
            physicalMemoryBytes: physicalMemory,
            pressureLevel: pressure
        )
    }
}
