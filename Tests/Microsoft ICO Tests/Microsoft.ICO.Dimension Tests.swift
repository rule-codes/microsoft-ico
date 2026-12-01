import Microsoft_ICO
import Testing

enum `Microsoft.ICO.Dimension Tests` {}

extension `Microsoft.ICO.Dimension Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Microsoft.ICO.Dimension Tests`.Test.Unit {

    @Test
    func `256 is stored as byte 0`() throws {
        #expect(try #require(Microsoft.ICO.Dimension(pixels: 256)).byte == 0)
        #expect(Microsoft.ICO.Dimension(byte: 0).pixels == 256)
    }

    @Test(arguments: UInt16(1)...255)
    func `every other size is stored as itself`(pixels: UInt16) throws {
        let dimension = try #require(Microsoft.ICO.Dimension(pixels: pixels))
        #expect(UInt16(dimension.byte) == pixels)
        #expect(Microsoft.ICO.Dimension(byte: dimension.byte) == dimension)
    }
}

extension `Microsoft.ICO.Dimension Tests`.Test.`Edge Case` {

    @Test
    func `0 and 257 are not sizes`() {
        #expect(Microsoft.ICO.Dimension(pixels: 0) == nil)
        #expect(Microsoft.ICO.Dimension(pixels: 257) == nil)
    }
}
