import Microsoft_ICO
import Testing

enum `Microsoft.ICO.File Tests` {}

extension `Microsoft.ICO.File Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `Microsoft.ICO.File Tests` {
    static func png(_ tail: [UInt8]) -> [UInt8] {
        Microsoft.ICO.Image.signature + tail
    }

    static let small = png([0x01, 0x02, 0x03, 0x04])
    static let large = png([0x05, 0x06])

    static let file = Microsoft.ICO.File(entries: [
        Microsoft.ICO.Entry(width: 16, height: 16, image: .png(small)),
        Microsoft.ICO.Entry(width: 256, height: 256, image: .png(large)),
    ])
}

extension `Microsoft.ICO.File Tests`.Test.Unit {

    @Test
    func `an icon of two PNG images reads back to the same entries`() throws {
        let file = `Microsoft.ICO.File Tests`.file
        let read = try Microsoft.ICO.File(parsing: file.bytes)
        #expect(read == file)
        let images: [Microsoft.ICO.Image] = [
            .png(`Microsoft.ICO.File Tests`.small), .png(`Microsoft.ICO.File Tests`.large),
        ]
        #expect(read.entries.map(\.image) == images)
    }

    @Test
    func `the directory is laid out as ICONDIR and ICONDIRENTRY, little-endian, before the images`() {
        let bytes = `Microsoft.ICO.File Tests`.file.bytes
        let directory: [UInt8] = [
            0x00, 0x00, 0x01, 0x00, 0x02, 0x00,
            0x10, 0x10, 0x00, 0x00, 0x01, 0x00, 0x20, 0x00,
            0x0C, 0x00, 0x00, 0x00, 0x26, 0x00, 0x00, 0x00,
            0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x20, 0x00,
            0x0A, 0x00, 0x00, 0x00, 0x32, 0x00, 0x00, 0x00,
        ]
        #expect(bytes == directory + `Microsoft.ICO.File Tests`.small + `Microsoft.ICO.File Tests`.large)
    }

    @Test
    func `a size of 256 is written as 0 and read back as 256`() throws {
        let file = Microsoft.ICO.File(entries: [
            Microsoft.ICO.Entry(width: 256, height: 48, image: .png(`Microsoft.ICO.File Tests`.small))
        ])
        let bytes = file.bytes
        #expect(bytes[6] == 0)
        #expect(bytes[7] == 48)
        let entry = try #require(try Microsoft.ICO.File(parsing: bytes).entries.first)
        #expect(entry.width.pixels == 256)
        #expect(entry.height.pixels == 48)
    }

    @Test
    func `a canonical file renders back to the same bytes`() throws {
        let bytes = `Microsoft.ICO.File Tests`.file.bytes
        #expect(try Microsoft.ICO.File(parsing: bytes).bytes == bytes)
    }

    @Test
    func `an image without the PNG signature reads as a bitmap`() throws {
        let bitmap: [UInt8] = [0x28, 0x00, 0x00, 0x00, 0x10, 0x00, 0x00, 0x00, 0x20, 0x00, 0x00, 0x00]
        let file = Microsoft.ICO.File(entries: [
            Microsoft.ICO.Entry(width: 16, height: 16, planes: 1, bitCount: 32, image: .bitmap(bitmap))
        ])
        #expect(try Microsoft.ICO.File(parsing: file.bytes).entries.first?.image == .bitmap(bitmap))
    }

    @Test
    func `an icon with no images is six bytes`() throws {
        let bytes = Microsoft.ICO.File(entries: []).bytes
        #expect(bytes == [0x00, 0x00, 0x01, 0x00, 0x00, 0x00])
        #expect(try Microsoft.ICO.File(parsing: bytes).entries.isEmpty)
    }

    @Test
    func `an image may lie anywhere in the data`() throws {
        let image = `Microsoft.ICO.File Tests`.small
        var bytes: [UInt8] = [0x00, 0x00, 0x01, 0x00, 0x01, 0x00]
        bytes += [
            0x20, 0x20, 0x00, 0x00, 0x01, 0x00, 0x20, 0x00, UInt8(image.count), 0x00, 0x00, 0x00, 26, 0x00, 0x00, 0x00,
        ]
        bytes += [0xFF, 0xFF, 0xFF, 0xFF] + image
        let entry = try #require(try Microsoft.ICO.File(parsing: bytes).entries.first)
        #expect(entry.width.pixels == 32)
        #expect(entry.image == .png(image))
    }

    @Test
    func `an entry keeps colorCount, planes and bitCount as stored, and defaults them to 0, 1 and 32`() throws {
        let built = Microsoft.ICO.Entry(width: 16, height: 16, image: .png(`Microsoft.ICO.File Tests`.small))
        #expect(built.colorCount == 0)
        #expect(built.planes == 1)
        #expect(built.bitCount == 32)
        let stored = Microsoft.ICO.Entry(
            width: 16,
            height: 16,
            colorCount: 16,
            planes: 0,
            bitCount: 4,
            image: .bitmap([0x01, 0x02])
        )
        let read = try #require(try Microsoft.ICO.File(parsing: Microsoft.ICO.File(entries: [stored]).bytes).entries.first)
        #expect(read == stored)
    }

    @Test
    func `an image is kept as stored, not decoded`() throws {
        let png = Microsoft.ICO.Image.signature + [0xFF, 0xFF]
        let bitmap: [UInt8] = [0xDE, 0xAD]
        let file = Microsoft.ICO.File(entries: [
            Microsoft.ICO.Entry(width: 1, height: 1, image: .png(png)),
            Microsoft.ICO.Entry(width: 1, height: 1, image: .bitmap(bitmap)),
        ])
        let images = try Microsoft.ICO.File(parsing: file.bytes).entries.map(\.image)
        #expect(images == [.png(png), .bitmap(bitmap)])
    }
}

extension `Microsoft.ICO.File Tests`.Test.`Edge Case` {

    @Test
    func `data shorter than ICONDIR is refused`() {
        #expect(throws: Microsoft.ICO.File.Error.truncatedDirectory) {
            try Microsoft.ICO.File(parsing: [0x00, 0x00, 0x01, 0x00])
        }
    }

    @Test
    func `data that ends inside an ICONDIRENTRY is refused`() {
        let bytes = Array(`Microsoft.ICO.File Tests`.file.bytes.prefix(30))
        #expect(throws: Microsoft.ICO.File.Error.truncatedDirectory) {
            try Microsoft.ICO.File(parsing: bytes)
        }
    }

    @Test
    func `a non-zero idReserved is refused`() {
        var bytes = `Microsoft.ICO.File Tests`.file.bytes
        bytes[0] = 1
        #expect(throws: Microsoft.ICO.File.Error.reserved(1)) {
            try Microsoft.ICO.File(parsing: bytes)
        }
    }

    @Test
    func `a cursor, idType 2, is refused`() {
        var bytes = `Microsoft.ICO.File Tests`.file.bytes
        bytes[2] = 2
        #expect(throws: Microsoft.ICO.File.Error.type(2)) {
            try Microsoft.ICO.File(parsing: bytes)
        }
    }

    @Test
    func `a non-zero bReserved is refused`() {
        var bytes = `Microsoft.ICO.File Tests`.file.bytes
        bytes[6 + 16 + 3] = 0xFF
        #expect(throws: Microsoft.ICO.File.Error.entryReserved(0xFF, index: 1)) {
            try Microsoft.ICO.File(parsing: bytes)
        }
    }

    @Test
    func `an image that reaches past the end is refused`() {
        let bytes = Array(`Microsoft.ICO.File Tests`.file.bytes.dropLast())
        #expect(throws: Microsoft.ICO.File.Error.imageOutOfBounds(index: 1)) {
            try Microsoft.ICO.File(parsing: bytes)
        }
    }

    @Test
    func `an image offset past the end is refused`() {
        var bytes = `Microsoft.ICO.File Tests`.file.bytes
        bytes[6 + 12 + 3] = 0xFF
        #expect(throws: Microsoft.ICO.File.Error.imageOutOfBounds(index: 0)) {
            try Microsoft.ICO.File(parsing: bytes)
        }
    }

    @Test
    func `an empty image is refused`() {
        var bytes = `Microsoft.ICO.File Tests`.file.bytes
        bytes[6 + 8] = 0
        #expect(throws: Microsoft.ICO.File.Error.emptyImage(index: 0)) {
            try Microsoft.ICO.File(parsing: bytes)
        }
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.timeLimit(.minutes(1)))
        func `writing more than 65 535 images stops with a precondition failure`() async {
            await #expect(processExitsWith: .failure) {
                let entry = Microsoft.ICO.Entry(width: 1, height: 1, image: .bitmap([0x00]))
                _ = Microsoft.ICO.File(entries: Array(repeating: entry, count: 65_536)).bytes
            }
        }
    #endif
}
