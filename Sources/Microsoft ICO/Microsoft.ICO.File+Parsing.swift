extension Microsoft.ICO.File {
    /// Reads an icon file into its entries.
    ///
    /// Each image is read from `dwImageOffset` for `dwBytesInRes` bytes, wherever it lies in the data.
    public init(parsing bytes: [UInt8]) throws(Error) {
        guard bytes.count >= Self.headerSize else { throw .truncatedDirectory }
        let reserved = bytes.littleEndian(UInt16.self, at: 0)
        guard reserved == 0 else { throw .reserved(reserved) }
        let type = bytes.littleEndian(UInt16.self, at: 2)
        guard type == Self.type else { throw .type(type) }
        let count = Int(bytes.littleEndian(UInt16.self, at: 4))
        guard bytes.count >= Self.headerSize + Self.entrySize * count else { throw .truncatedDirectory }

        var entries: [Microsoft.ICO.Entry] = []
        entries.reserveCapacity(count)
        for index in 0..<count {
            entries.append(try Self.entry(at: index, in: bytes))
        }
        self.init(entries: entries)
    }

    private static func entry(at index: Int, in bytes: [UInt8]) throws(Error) -> Microsoft.ICO.Entry {
        let start = headerSize + entrySize * index
        let reserved = bytes[start + 3]
        guard reserved == 0 else { throw .entryReserved(reserved, index: index) }
        let size = Int(bytes.littleEndian(UInt32.self, at: start + 8))
        let offset = Int(bytes.littleEndian(UInt32.self, at: start + 12))
        guard size > 0 else { throw .emptyImage(index: index) }
        guard offset <= bytes.count, size <= bytes.count - offset else { throw .imageOutOfBounds(index: index) }
        return Microsoft.ICO.Entry(
            width: Microsoft.ICO.Dimension(byte: bytes[start]),
            height: Microsoft.ICO.Dimension(byte: bytes[start + 1]),
            colorCount: bytes[start + 2],
            planes: bytes.littleEndian(UInt16.self, at: start + 4),
            bitCount: bytes.littleEndian(UInt16.self, at: start + 6),
            image: Microsoft.ICO.Image(Array(bytes[offset..<(offset + size)]))
        )
    }
}

extension [UInt8] {
    func littleEndian<Integer: FixedWidthInteger>(_: Integer.Type, at offset: Int) -> Integer {
        self[offset..<(offset + Integer.bitWidth / 8)].reversed().reduce(0) { $0 << 8 | Integer($1) }
    }
}
