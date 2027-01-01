import Darwin
import Foundation

struct InterfaceCounters: Equatable {
    let name: String
    let inBytes: UInt64
    let outBytes: UInt64
    let isUp: Bool
    let isRunning: Bool
    let isLoopback: Bool

    var isActiveNonLoopback: Bool {
        isUp && isRunning && !isLoopback
    }
}

struct NetworkSpeedCalculator {
    private var lastDevice: String?
    private var lastInBytes: UInt64?
    private var lastOutBytes: UInt64?
    private var lastTimestamp: TimeInterval?

    mutating func reset() {
        lastDevice = nil
        lastInBytes = nil
        lastOutBytes = nil
        lastTimestamp = nil
    }

    mutating func sample(
        device: String,
        inBytes: UInt64,
        outBytes: UInt64,
        timestamp: TimeInterval
    ) -> (inBytesPerSecond: Double, outBytesPerSecond: Double) {
        let prevDevice = lastDevice
        let prevIn = lastInBytes
        let prevOut = lastOutBytes
        let prevTime = lastTimestamp

        lastDevice = device
        lastInBytes = inBytes
        lastOutBytes = outBytes
        lastTimestamp = timestamp

        guard
            prevDevice == device,
            let previousTime = prevTime,
            let previousIn = prevIn,
            let previousOut = prevOut,
            timestamp > previousTime
        else {
            return (0, 0)
        }

        let elapsed = timestamp - previousTime
        let inSpeed = inBytes >= previousIn ? Double(inBytes - previousIn) / elapsed : 0
        let outSpeed = outBytes >= previousOut ? Double(outBytes - previousOut) / elapsed : 0
        return (inSpeed, outSpeed)
    }
}

struct NetworkTopEntry: Equatable {
    let pid: Int
    let processName: String
    let inBytesPerSecond: Double
    let outBytesPerSecond: Double

    var totalSpeed: Double {
        inBytesPerSecond + outBytesPerSecond
    }
}

struct NetworkTopParser {
    private var lastInBytes: [Int: Double] = [:]
    private var lastOutBytes: [Int: Double] = [:]
    private var lastTimestamp: TimeInterval?

    mutating func reset() {
        lastInBytes.removeAll()
        lastOutBytes.removeAll()
        lastTimestamp = nil
    }

    mutating func parse(
        csv: String,
        timestamp: TimeInterval,
        minimumSpeed: Double = 100
    ) -> [NetworkTopEntry] {
        let rows = csv.split(separator: "\n").map(String.init)
        guard rows.count >= 2 else {
            return []
        }

        let headers = rows[0]
            .split(separator: ",", omittingEmptySubsequences: false)
            .map { $0.lowercased().trimmingCharacters(in: .whitespaces) }

        guard
            let inBytesIndex = headers.firstIndex(of: "bytes_in"),
            let outBytesIndex = headers.firstIndex(of: "bytes_out")
        else {
            return []
        }

        let previousTime = lastTimestamp
        lastTimestamp = timestamp
        let elapsed = previousTime.map { timestamp - $0 } ?? 0

        var seenPids = Set<Int>()
        var nextInBytes: [Int: Double] = [:]
        var nextOutBytes: [Int: Double] = [:]
        var entries: [NetworkTopEntry] = []

        for row in rows.dropFirst() {
            let cols = row.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
            guard
                cols.indices.contains(0),
                cols.indices.contains(inBytesIndex),
                cols.indices.contains(outBytesIndex)
            else {
                continue
            }

            let processParts = cols[0].split(separator: ".").map(String.init)
            guard
                processParts.count >= 2,
                let pid = Int(processParts.last ?? ""),
                let inBytes = Double(cols[inBytesIndex]),
                let outBytes = Double(cols[outBytesIndex]),
                inBytes.isFinite,
                outBytes.isFinite
            else {
                continue
            }

            let processName = processParts.dropLast().joined(separator: ".")
            seenPids.insert(pid)

            let prevIn = lastInBytes[pid]
            let prevOut = lastOutBytes[pid]
            nextInBytes[pid] = inBytes
            nextOutBytes[pid] = outBytes

            guard elapsed > 0, prevIn != nil || prevOut != nil else {
                continue
            }

            let inSpeed = prevIn.map { inBytes >= $0 ? (inBytes - $0) / elapsed : 0 } ?? 0
            let outSpeed = prevOut.map { outBytes >= $0 ? (outBytes - $0) / elapsed : 0 } ?? 0
            let entry = NetworkTopEntry(
                pid: pid,
                processName: processName,
                inBytesPerSecond: inSpeed,
                outBytesPerSecond: outSpeed
            )

            if entry.totalSpeed >= minimumSpeed {
                entries.append(entry)
            }
        }

        lastInBytes = nextInBytes.filter { seenPids.contains($0.key) }
        lastOutBytes = nextOutBytes.filter { seenPids.contains($0.key) }

        return entries.sorted { $0.totalSpeed > $1.totalSpeed }
    }
}

enum NetworkSampler {
    static func readInterfaceCounters() -> [String: InterfaceCounters] {
        var mib: [Int32] = [CTL_NET, PF_ROUTE, 0, 0, NET_RT_IFLIST2, 0]
        var length = 0
        guard sysctl(&mib, UInt32(mib.count), nil, &length, nil, 0) == 0, length > 0 else {
            return [:]
        }

        var buffer = [UInt8](repeating: 0, count: length)
        guard sysctl(&mib, UInt32(mib.count), &buffer, &length, nil, 0) == 0, length > 0 else {
            return [:]
        }

        let validLength = min(length, buffer.count)
        let header2Size = MemoryLayout<if_msghdr2>.size
        guard let sdlDataOffset = MemoryLayout<sockaddr_dl>.offset(of: \.sdl_data) else {
            return [:]
        }

        // All PF_ROUTE messages share the 4-byte prefix: msglen (UInt16), version (UInt8), type (UInt8).
        let commonHeaderSize = 4
        var result: [String: InterfaceCounters] = [:]

        buffer.withUnsafeBytes { raw in
            var offset = 0
            while offset + commonHeaderSize <= validLength {
                let rawMsgLen: UInt16 = copyUnaligned(from: raw, byteOffset: offset)
                let msgType: UInt8 = copyUnaligned(from: raw, byteOffset: offset + 3)
                let msgLen = Int(rawMsgLen)
                guard msgLen >= commonHeaderSize, offset + msgLen <= validLength else {
                    break
                }

                if msgType == RTM_IFINFO2, msgLen >= header2Size + sdlDataOffset + 1 {
                    let ifm2: if_msghdr2 = copyUnaligned(from: raw, byteOffset: offset)
                    let sdlOffset = offset + header2Size
                    let sdl: sockaddr_dl = copyUnaligned(from: raw, byteOffset: sdlOffset)
                    let nameLen = Int(sdl.sdl_nlen)
                    let nameOffset = sdlOffset + sdlDataOffset

                    if nameLen > 0, nameOffset + nameLen <= offset + msgLen,
                       let baseAddress = raw.baseAddress
                    {
                        let namePtr = baseAddress.advanced(by: nameOffset).assumingMemoryBound(to: UInt8.self)
                        let bytes = UnsafeBufferPointer(start: namePtr, count: nameLen)
                        if let name = String(bytes: bytes, encoding: .utf8), !name.isEmpty {
                            let flags = ifm2.ifm_flags
                            result[name] = InterfaceCounters(
                                name: name,
                                inBytes: ifm2.ifm_data.ifi_ibytes,
                                outBytes: ifm2.ifm_data.ifi_obytes,
                                isUp: (flags & IFF_UP) != 0,
                                isRunning: (flags & IFF_RUNNING) != 0,
                                isLoopback: (flags & IFF_LOOPBACK) != 0
                            )
                        }
                    }
                }

                offset += msgLen
            }
        }

        return result
    }

    private static func copyUnaligned<T>(from raw: UnsafeRawBufferPointer, byteOffset: Int) -> T {
        let value = UnsafeMutablePointer<T>.allocate(capacity: 1)
        defer { value.deallocate() }
        if let baseAddress = raw.baseAddress {
            memcpy(value, baseAddress.advanced(by: byteOffset), MemoryLayout<T>.size)
        }
        return value.pointee
    }
}
