import Foundation

struct TopRamEntry: Equatable {
    let pid: Int
    let command: String
    let megabytes: Double
    let percentage: Double
}

struct TopCpuEntry: Equatable {
    let pid: Int
    let command: String
    let cpu: Double
}

enum TopProcessParser {
    static func parseMemoryMegabytes(_ raw: String) -> Double? {
        var cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        while let last = cleaned.last, last == "+" || last == "-" {
            cleaned.removeLast()
        }
        guard !cleaned.isEmpty else {
            return nil
        }

        let multiplier: Double
        if let last = cleaned.last, last.isLetter {
            switch last.uppercased() {
            case "B":
                multiplier = 1.0 / (1024.0 * 1024.0)
            case "K":
                multiplier = 1.0 / 1024.0
            case "M":
                multiplier = 1.0
            case "G":
                multiplier = 1024.0
            case "T":
                multiplier = 1024.0 * 1024.0
            default:
                return nil
            }
            cleaned.removeLast()
        } else {
            multiplier = 1.0
        }

        guard let value = Double(cleaned), value.isFinite, value >= 0 else {
            return nil
        }
        return value * multiplier
    }

    static func parseRamRows(lines: [String], totalMemoryMB: Double) -> [TopRamEntry] {
        guard let (separatorIndex, titleRow) = findHeader(in: lines) else {
            return []
        }
        guard titleRow.contains("pid"), titleRow.contains("mem"), titleRow.contains("command") else {
            return []
        }

        let startIndex = separatorIndex + 2
        guard startIndex < lines.count else {
            return []
        }

        return lines[startIndex...].compactMap { line in
            let tokens = line.split(whereSeparator: \.isWhitespace).map(String.init)
            guard
                tokens.count >= 3,
                let pid = Int(tokens[0]),
                pid != 0,
                let rawRam = tokens.last,
                let megabytes = parseMemoryMegabytes(rawRam)
            else {
                return nil
            }

            let command = tokens[1..<(tokens.count - 1)].joined(separator: " ")
            let percentage = (totalMemoryMB > 0 && totalMemoryMB.isFinite) ? (megabytes / totalMemoryMB) * 100.0 : 0
            return TopRamEntry(
                pid: pid,
                command: command,
                megabytes: megabytes,
                percentage: percentage
            )
        }
    }

    static func parseCpuRows(lines: [String]) -> [TopCpuEntry] {
        guard let (separatorIndex, titleRow) = findHeader(in: lines) else {
            return []
        }
        guard titleRow.contains("pid"), titleRow.contains("cpu"), titleRow.contains("command") else {
            return []
        }

        let startIndex = separatorIndex + 2
        guard startIndex < lines.count else {
            return []
        }

        return lines[startIndex...].compactMap { line in
            let tokens = line.split(whereSeparator: \.isWhitespace).map(String.init)
            guard
                tokens.count >= 3,
                let pid = Int(tokens[0]),
                let cpu = Double(tokens[1]),
                cpu.isFinite,
                cpu >= 0.1
            else {
                return nil
            }

            let command = tokens[2...].joined(separator: " ")
            return TopCpuEntry(pid: pid, command: command, cpu: cpu)
        }
    }

    private static func findHeader(in lines: [String]) -> (separatorIndex: Int, titleRow: String)? {
        guard let separatorIndex = lines.firstIndex(of: ""), lines.indices.contains(separatorIndex + 1) else {
            return nil
        }
        return (separatorIndex, lines[separatorIndex + 1].lowercased())
    }
}
