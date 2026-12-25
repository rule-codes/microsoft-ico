import Product_Macro

extension Microsoft.ICO {
    @Memberwise
    @frozen public struct Entry: Hashable {
        public var width: Microsoft.ICO.Dimension
        public var height: Microsoft.ICO.Dimension
        public var colorCount: UInt8 = 0
        public var planes: UInt16 = 1
        public var bitCount: UInt16 = 32
        public var image: Microsoft.ICO.Image
    }
}
