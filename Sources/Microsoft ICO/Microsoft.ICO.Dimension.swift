extension Microsoft.ICO {
    /// The width or height of an image in an icon, 1 to 256 pixels.
    ///
    /// `ICONDIRENTRY` stores it in one byte (`bWidth`, `bHeight`), where 0 means 256.
    public struct Dimension: Sendable, Hashable {
        /// The size in pixels, 1 to 256.
        public let pixels: UInt16

        /// Returns `nil` when `pixels` is not 1 to 256.
        public init?(pixels: UInt16) {
            guard (1...256).contains(pixels) else { return nil }
            self.pixels = pixels
        }
    }
}

extension Microsoft.ICO.Dimension {
    /// The dimension a stored byte names: 0 is 256.
    public init(byte: UInt8) {
        self.init(unchecked: byte == 0 ? 256 : UInt16(byte))
    }

    private init(unchecked pixels: UInt16) {
        guard let dimension = Self(pixels: pixels) else {
            preconditionFailure("An icon dimension is 1 to 256 pixels, not \(pixels).")
        }
        self = dimension
    }

    /// The byte `ICONDIRENTRY` stores: 256 is 0.
    public var byte: UInt8 {
        UInt8(truncatingIfNeeded: pixels)
    }
}

extension Microsoft.ICO.Dimension: ExpressibleByIntegerLiteral {
    public init(integerLiteral pixels: UInt16) {
        self.init(unchecked: pixels)
    }
}
