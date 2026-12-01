extension Microsoft.ICO {
    /// The data of one image in an icon.
    public enum Image: Sendable, Hashable {
        /// A complete PNG file, signature included.
        case png([UInt8])
        /// A device-independent bitmap: a `BITMAPINFOHEADER`, the color table, the XOR mask and the AND mask,
        /// without the `BITMAPFILEHEADER` of a BMP file.
        case bitmap([UInt8])
    }
}

extension Microsoft.ICO.Image {
    /// The eight bytes every PNG file starts with.
    public static let signature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]

    /// Reads stored image data: PNG when it starts with the PNG signature, a bitmap otherwise.
    public init(_ bytes: [UInt8]) {
        self = bytes.starts(with: Self.signature) ? .png(bytes) : .bitmap(bytes)
    }

    /// The bytes stored in the icon file.
    public var bytes: [UInt8] {
        switch self {
        case .png(let bytes), .bitmap(let bytes): bytes
        }
    }
}
