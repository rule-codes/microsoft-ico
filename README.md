# microsoft-ico

Use this package when you write or read an `.ico` file, such as `favicon.ico`: the icon format that Microsoft documents in "Icons" as an `ICONDIR` followed by one `ICONDIRENTRY` per image. Build a `Microsoft.ICO.File` from `Microsoft.ICO.Entry`s and write it with `bytes`; read one with `Microsoft.ICO.File(parsing:)`, which refuses a file that breaks the format with a `Microsoft.ICO.File.Error`. The package declares the `Microsoft` namespace, as no other package declares it yet.

## Laws

- `bytes` writes `ICONDIR` (`idReserved` 0, `idType` 1, `idCount`), then every `ICONDIRENTRY` in entry order, then every image in the same order with no gap. All integers are little-endian. `dwBytesInRes` is the size of the image and `dwImageOffset` is where it starts. `bReserved` is written as 0.
- A width or height is a `Microsoft.ICO.Dimension`, 1 to 256 pixels. 256 is stored as the byte 0, and the byte 0 reads as 256.
- An image is `.png`, a complete PNG file, or `.bitmap`, a device-independent bitmap without the 14-byte `BITMAPFILEHEADER` of a BMP file. On read, data that starts with the PNG signature is `.png` and all other data is `.bitmap`. The package does not decode either; it keeps the bytes as stored. `colorCount`, `planes` and `bitCount` are kept as stored too, and default to 0, 1 and 32 when you build an entry.
- Reading refuses data that ends inside the directory (`truncatedDirectory`), an `idReserved` that is not 0 (`reserved`), an `idType` that is not 1 (`type`; a cursor file has 2), a `bReserved` that is not 0 (`entryReserved`), an image of 0 bytes (`emptyImage`) and an image that reaches past the end of the data (`imageOutOfBounds`). Each entry error names the entry's index.
- An image may lie anywhere in the data, and data that no entry points to is ignored. A file read from canonical bytes, as `bytes` writes them, renders back to the same bytes, and a built file reads back to the same file.
- A file holds at most 65 535 images and is smaller than 4 GiB; `bytes` stops with a precondition failure otherwise. A file with no images is allowed.
