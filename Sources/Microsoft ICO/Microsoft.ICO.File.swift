extension Microsoft.ICO {
    @frozen public struct File: Sendable, Hashable {
        public var entries: [Microsoft.ICO.Entry]

        public init(entries: [Microsoft.ICO.Entry]) {
            self.entries = entries
        }
    }
}

extension Microsoft.ICO.File {
    public static let type: UInt16 = 1
    public static let headerSize = 6
    public static let entrySize = 16
}
