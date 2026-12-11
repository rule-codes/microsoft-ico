extension Microsoft.ICO {
    @frozen public struct Entry: Sendable, Hashable {
        public var width: Microsoft.ICO.Dimension
        public var height: Microsoft.ICO.Dimension
        public var colorCount: UInt8
        public var planes: UInt16
        public var bitCount: UInt16
        public var image: Microsoft.ICO.Image

        public init(
            width: Microsoft.ICO.Dimension,
            height: Microsoft.ICO.Dimension,
            colorCount: UInt8 = 0,
            planes: UInt16 = 1,
            bitCount: UInt16 = 32,
            image: Microsoft.ICO.Image
        ) {
            self.width = width
            self.height = height
            self.colorCount = colorCount
            self.planes = planes
            self.bitCount = bitCount
            self.image = image
        }
    }
}
