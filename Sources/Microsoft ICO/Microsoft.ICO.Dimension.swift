extension Microsoft.ICO {
    @frozen public struct Dimension: Sendable, Hashable {
        public let pixels: UInt16

        public init?(pixels: UInt16) {
            guard (1...256).contains(pixels) else { return nil }
            self.pixels = pixels
        }
    }
}

extension Microsoft.ICO.Dimension {
    public init(byte: UInt8) {
        self.init(unchecked: byte == 0 ? 256 : UInt16(byte))
    }

    private init(unchecked pixels: UInt16) {
        guard let dimension = Self(pixels: pixels) else {
            preconditionFailure()
        }
        self = dimension
    }

    public var byte: UInt8 {
        UInt8(truncatingIfNeeded: pixels)
    }
}

extension Microsoft.ICO.Dimension: ExpressibleByIntegerLiteral {
    public init(integerLiteral pixels: UInt16) {
        self.init(unchecked: pixels)
    }
}
