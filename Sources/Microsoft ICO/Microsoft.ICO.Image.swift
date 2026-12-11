extension Microsoft.ICO {
    @frozen public enum Image: Sendable, Hashable {
        case png([UInt8])
        case bitmap([UInt8])
    }
}

extension Microsoft.ICO.Image {
    public static let signature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]

    public init(_ bytes: [UInt8]) {
        self = bytes.starts(with: Self.signature) ? .png(bytes) : .bitmap(bytes)
    }

    public var bytes: [UInt8] {
        switch self {
        case .png(let bytes), .bitmap(let bytes): bytes
        }
    }
}
