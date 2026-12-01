extension Microsoft.ICO.File {
    public enum Error: Swift::Error, Sendable, Equatable {
        /// The data ends inside `ICONDIR` or one of its entries.
        case truncatedDirectory
        /// `idReserved` is not 0.
        case reserved(UInt16)
        /// `idType` is not 1, the type of an icon.
        case type(UInt16)
        /// `bReserved` of the entry at `index` is not 0.
        case entryReserved(UInt8, index: Int)
        /// The image of the entry at `index` is empty.
        case emptyImage(index: Int)
        /// The image of the entry at `index` reaches past the end of the data.
        case imageOutOfBounds(index: Int)
    }
}
