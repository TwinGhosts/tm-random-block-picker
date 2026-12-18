const uint iconChunkId = 0x2E001004;

MemoryBuffer@ ReadIconImage(MemoryBuffer@ buffer)
{
    buffer.Seek(0);
    if (buffer.GetSize() < 17 || buffer.ReadString(3) != "GBX")
    {
        return null;
    }
    uint16 version = buffer.ReadUInt16();
    if (version < 6)
    {
        return null;
    }
    buffer.Seek(4, 1);
    buffer.ReadUInt32();

    uint userDataSize = buffer.ReadUInt32();
    if (userDataSize == 0)
    {
        return null;
    }
    uint chunkCount = buffer.ReadUInt32();

    array<uint> chunkIds;
    array<uint> chunkSizes;
    for (uint i = 0; i < chunkCount; i++)
    {
        chunkIds.InsertLast(buffer.ReadUInt32());
        chunkSizes.InsertLast(buffer.ReadUInt32() & 0x7FFFFFFF);
    }

    for (uint i = 0; i < chunkCount; i++)
    {
        if (chunkIds[i] == iconChunkId)
        {
            return ParseIconChunk(buffer);
        }
        buffer.Seek(chunkSizes[i], 1);
    }
    return null;
}

MemoryBuffer@ ParseIconChunk(MemoryBuffer@ buffer)
{
    uint16 rawWidth = buffer.ReadUInt16();
    uint16 rawHeight = buffer.ReadUInt16();
    uint width = rawWidth & 0x7FFF;
    uint height = rawHeight & 0x7FFF;
    bool isWebp = (rawWidth & 0x8000) != 0 && (rawHeight & 0x8000) != 0;

    if (isWebp)
    {
        buffer.ReadUInt16();
        uint length = buffer.ReadUInt32();
        return buffer.ReadBuffer(length);
    }

    if (width == 0 || height == 0)
    {
        return null;
    }
    return RgbaToTga(buffer, width, height);
}
