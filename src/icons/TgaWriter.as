MemoryBuffer@ RgbaToTga(MemoryBuffer@ buffer, uint width, uint height)
{
    MemoryBuffer@ tgaBuffer = MemoryBuffer();
    tgaBuffer.Write(uint8(0));
    tgaBuffer.Write(uint8(0));
    tgaBuffer.Write(uint8(2));
    for (int i = 0; i < 5; i++)
    {
        tgaBuffer.Write(uint8(0));
    }
    tgaBuffer.Write(uint16(0));
    tgaBuffer.Write(uint16(0));
    tgaBuffer.Write(uint16(width));
    tgaBuffer.Write(uint16(height));
    tgaBuffer.Write(uint8(32));
    tgaBuffer.Write(uint8(0x28));

    uint pixelCount = width * height;
    for (uint i = 0; i < pixelCount; i++)
    {
        uint8 red = buffer.ReadUInt8();
        uint8 green = buffer.ReadUInt8();
        uint8 blue = buffer.ReadUInt8();
        uint8 alpha = buffer.ReadUInt8();
        tgaBuffer.Write(blue);
        tgaBuffer.Write(green);
        tgaBuffer.Write(red);
        tgaBuffer.Write(alpha);
    }
    tgaBuffer.Seek(0);
    return tgaBuffer;
}
