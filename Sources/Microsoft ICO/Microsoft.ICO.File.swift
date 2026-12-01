extension Microsoft.ICO {
    /// An icon file: an `ICONDIR` and its entries, each with its image.
    public struct File: Sendable, Hashable {
        /// The images, in directory order.
        public var entries: [Microsoft.ICO.Entry]

        public init(entries: [Microsoft.ICO.Entry]) {
            self.entries = entries
        }
    }
}

extension Microsoft.ICO.File {
    /// `idType` of an icon file.
    public static let type: UInt16 = 1
    /// The size of `ICONDIR` without its entries.
    public static let headerSize = 6
    /// The size of one `ICONDIRENTRY`.
    public static let entrySize = 16
}
