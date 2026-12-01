extension Microsoft.ICO.File {
    /// The icon file: `ICONDIR`, then every `ICONDIRENTRY`, then the images in entry order.
    ///
    /// - Precondition: At most 65 535 entries, and the file is smaller than 4 GiB.
    public var bytes: [UInt8] {
        precondition(entries.count <= Int(UInt16.max), "An icon file holds at most 65 535 images.")
        var bytes: [UInt8] = []
        bytes.reserveCapacity(
            Self.headerSize + Self.entrySize * entries.count + entries.reduce(0) { $0 + $1.image.bytes.count }
        )
        bytes.append(littleEndian: UInt16(0))
        bytes.append(littleEndian: Self.type)
        bytes.append(littleEndian: UInt16(entries.count))

        var offset = Self.headerSize + Self.entrySize * entries.count
        for entry in entries {
            let size = entry.image.bytes.count
            precondition(offset + size <= Int(UInt32.max), "An icon file is smaller than 4 GiB.")
            bytes.append(entry.width.byte)
            bytes.append(entry.height.byte)
            bytes.append(entry.colorCount)
            bytes.append(0)
            bytes.append(littleEndian: entry.planes)
            bytes.append(littleEndian: entry.bitCount)
            bytes.append(littleEndian: UInt32(size))
            bytes.append(littleEndian: UInt32(offset))
            offset += size
        }
        for entry in entries {
            bytes.append(contentsOf: entry.image.bytes)
        }
        return bytes
    }
}

extension [UInt8] {
    mutating func append<Integer: FixedWidthInteger>(littleEndian value: Integer) {
        var value = value
        for _ in 0..<(Integer.bitWidth / 8) {
            append(UInt8(truncatingIfNeeded: value))
            value >>= 8
        }
    }
}
