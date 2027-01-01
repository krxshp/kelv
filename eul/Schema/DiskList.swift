//
//  DiskList.swift
//  eul
//
//  Created by Gao Sun on 2020/11/1.
//  Copyright © 2020 Gao Sun. All rights reserved.
//

import Foundation
import SharedLibrary

struct DiskList {
    static let volumesPath = "/Volumes"
    static func pathForName(_ name: String) -> String {
        volumesPath + "/" + name
    }

    struct Disk: Identifiable {
        let name: String
        let path: String
        let size: UInt64
        let freeSize: UInt64
        let isEjectable: Bool
        let isRoot: Bool

        var id: String {
            path
        }

        var sizeString: String {
            ByteUnit(size, kilo: 1000).readable
        }

        var freeSizeString: String {
            ByteUnit(freeSize, kilo: 1000).readable
        }

        var usedSizeString: String {
            ByteUnit(DiskUsageCalculator.usedBytes(size: size, freeSize: freeSize), kilo: 1000).readable
        }
    }

    let disks: [Disk]
}
