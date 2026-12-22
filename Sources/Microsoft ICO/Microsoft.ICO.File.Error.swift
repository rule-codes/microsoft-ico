extension Microsoft.ICO.File {
    @frozen public enum Error: Swift::Error, Equatable {
        case truncatedDirectory
        case reserved(UInt16)
        case type(UInt16)
        case entryReserved(UInt8, index: Int)
        case emptyImage(index: Int)
        case imageOutOfBounds(index: Int)
    }
}

extension Microsoft.ICO.File.Error: Swift.Hashable {}
