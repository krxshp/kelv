import Foundation

struct VolumeMetrics: Equatable {
    let name: String
    let path: String
    let size: UInt64
    let freeSize: UInt64
    let isEjectable: Bool
    let isRoot: Bool
}

enum DiskUsageCalculator {
    static func resolveFreeBytes(
        total: UInt64,
        importantAvailable: Int64?,
        standardAvailable: Int?,
        fallbackFree: UInt64?
    ) -> UInt64? {
        if let important = importantAvailable, important > 0 {
            return min(UInt64(important), total)
        }
        if let standard = standardAvailable, standard >= 0 {
            return min(UInt64(standard), total)
        }
        if let fallback = fallbackFree {
            return min(fallback, total)
        }
        return nil
    }

    static func usedBytes(size: UInt64, freeSize: UInt64) -> UInt64 {
        size >= freeSize ? size - freeSize : 0
    }

    static func usageRatio(size: UInt64, freeSize: UInt64) -> Double? {
        guard size > 0 else {
            return nil
        }
        return Double(usedBytes(size: size, freeSize: freeSize)) / Double(size)
    }

    static func defaultDisk(from disks: [VolumeMetrics], selection: String) -> VolumeMetrics? {
        if !selection.isEmpty {
            return disks.first(where: { $0.name == selection })
        }
        return disks.first(where: { $0.isRoot }) ?? disks.first
    }

    static func readMountedVolumes() -> [VolumeMetrics] {
        let keys: [URLResourceKey] = [
            .volumeNameKey,
            .volumeIsInternalKey,
            .volumeIsRootFileSystemKey,
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey,
        ]
        guard let urls = FileManager.default.mountedVolumeURLs(
            includingResourceValuesForKeys: keys,
            options: [.skipHiddenVolumes]
        ) else {
            return []
        }

        let keySet = Set(keys)
        return urls.compactMap { url in
            let path = url.path
            let values = try? url.resourceValues(forKeys: keySet)
            let attrs = try? FileManager.default.attributesOfFileSystem(forPath: path)

            let fallbackTotal = attrs?[.systemSize] as? UInt64
            let fallbackFree = attrs?[.systemFreeSize] as? UInt64

            let total: UInt64?
            if let capacity = values?.volumeTotalCapacity, capacity > 0 {
                total = UInt64(capacity)
            } else {
                total = fallbackTotal
            }

            guard let resolvedTotal = total, resolvedTotal > 0 else {
                return nil
            }

            guard let resolvedFree = resolveFreeBytes(
                total: resolvedTotal,
                importantAvailable: values?.volumeAvailableCapacityForImportantUsage,
                standardAvailable: values?.volumeAvailableCapacity,
                fallbackFree: fallbackFree
            ) else {
                return nil
            }

            let isRoot = values?.volumeIsRootFileSystem ?? (path == "/")
            let isEjectable = isRoot ? false : !(values?.volumeIsInternal ?? false)
            let name = values?.volumeName ?? url.lastPathComponent

            return VolumeMetrics(
                name: name.isEmpty ? path : name,
                path: path,
                size: resolvedTotal,
                freeSize: resolvedFree,
                isEjectable: isEjectable,
                isRoot: isRoot
            )
        }
    }
}
