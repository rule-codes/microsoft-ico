extension Microsoft.ICO {
    /// One image in an icon, with the fields of its `ICONDIRENTRY`.
    public struct Entry: Sendable, Hashable {
        /// `bWidth`.
        public var width: Microsoft.ICO.Dimension
        /// `bHeight`.
        public var height: Microsoft.ICO.Dimension
        /// `bColorCount`: the number of colors, 0 for 8 or more bits per pixel.
        public var colorCount: UInt8
        /// `wPlanes`: the number of color planes.
        public var planes: UInt16
        /// `wBitCount`: the number of bits per pixel.
        public var bitCount: UInt16
        /// The image data, whose size and place become `dwBytesInRes` and `dwImageOffset`.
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
