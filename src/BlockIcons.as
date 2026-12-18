// Loads the inventory icon of a block from its .Gbx file.
//
// Every block file has its icon in the Gbx header (chunk 0x2E001004), either
// as a WebP image or as raw RGBA pixels. Official blocks live inside the game
// packs, so we first ask Openplanet to extract them to OpenplanetNext/Extract.
// This is the same approach Editor++ uses for its favorites panel.

const uint ICON_CHUNK_ID = 0x2E001004;

// Bumped on every reroll so icon loads from an older pick are dropped.
uint g_IconGeneration = 0;

void LoadPreviewsAsync()
{
    uint generation = ++g_IconGeneration;
    // Copy the list so a reroll can't change it while we load.
    array<BlockEntry@> blocks = g_Blocks;
    for (uint i = 0; i < blocks.Length; i++) {
        if (generation != g_IconGeneration) {
            return;
        }
        auto block = blocks[i];
        try {
            @block.Preview = LoadBlockIcon(block.Fid);
        } catch {
            warn("Could not load icon for " + block.Name + ": " + getExceptionInfo());
        }
        block.IconLoaded = true;
        yield();
    }
}

UI::Texture@ LoadBlockIcon(CSystemFidFile@ fid)
{
    if (fid is null) {
        return null;
    }

    string path = GetReadablePath(fid);
    if (path.Length == 0 || !IO::FileExists(path)) {
        trace("No readable file for " + fid.FileName);
        return null;
    }

    IO::File file(path, IO::FileMode::Read);
    MemoryBuffer@ buf = file.Read(file.Size());
    file.Close();

    MemoryBuffer@ image = ReadIconImage(buf);
    if (image is null) {
        return null;
    }

    auto tex = UI::LoadTexture(image);
    if (tex is null || tex.GetSize().x <= 0) {
        return null;
    }
    return tex;
}

// Returns a path on disk we can open for this fid, extracting it from the
// game packs first when needed.
string GetReadablePath(CSystemFidFile@ fid)
{
    string fullName = fid.FullFileName;

    // Custom blocks show up under a generated fake folder, but the real
    // file sits in the user's Blocks folder.
    const string customPrefix = "<fake>\\MemoryTemp\\BlockItems_GeneratedBlockInfos\\UserDrive\\Stadium";
    if (fullName.StartsWith(customPrefix) && fullName.EndsWith("bx_CustomBlock")) {
        return IO::FromUserGameFolder("Blocks" + fullName.SubStr(customPrefix.Length).Replace("bx_CustomBlock", "bx"));
    }

    if (!fid.IsReadOnly && fullName != "<virtual>" && !fullName.StartsWith("<fake>")) {
        return fullName;
    }

    string dir = fid.ParentFolder is null ? "" : string(fid.ParentFolder.FullDirName);
    if (!dir.StartsWith("<fake>")) {
        auto parts = dir.Split("GameData", 2);
        if (parts.Length < 2) {
            return "";
        }
        dir = "<fake>\\GameData" + parts[1];
    }

    string extracted = IO::FromDataFolder("Extract" + dir.SubStr(6) + fid.FileName);
    if (!IO::FileExists(extracted)) {
        Fids::Extract(fid);
    }
    return extracted;
}

// Reads the Gbx header and returns the icon as an image file in memory
// (WebP as stored, raw pixels converted to TGA), or null if there is none.
MemoryBuffer@ ReadIconImage(MemoryBuffer@ buf)
{
    buf.Seek(0);
    if (buf.GetSize() < 17 || buf.ReadString(3) != "GBX") {
        return null;
    }
    uint16 version = buf.ReadUInt16();
    if (version < 6) {
        return null;
    }
    buf.Seek(4, 1); // format bytes, e.g. "BUCR"
    buf.ReadUInt32(); // main class id

    uint userDataSize = buf.ReadUInt32();
    if (userDataSize == 0) {
        return null;
    }
    uint chunkCount = buf.ReadUInt32();

    // The chunk table comes first, then the chunk data in the same order.
    array<uint> ids;
    array<uint> sizes;
    for (uint i = 0; i < chunkCount; i++) {
        ids.InsertLast(buf.ReadUInt32());
        sizes.InsertLast(buf.ReadUInt32() & 0x7FFFFFFF);
    }

    for (uint i = 0; i < chunkCount; i++) {
        if (ids[i] == ICON_CHUNK_ID) {
            return ParseIconChunk(buf);
        }
        buf.Seek(sizes[i], 1);
    }
    return null;
}

MemoryBuffer@ ParseIconChunk(MemoryBuffer@ buf)
{
    uint16 rawWidth = buf.ReadUInt16();
    uint16 rawHeight = buf.ReadUInt16();
    uint width = rawWidth & 0x7FFF;
    uint height = rawHeight & 0x7FFF;
    bool isWebp = (rawWidth & 0x8000) != 0 && (rawHeight & 0x8000) != 0;

    if (isWebp) {
        buf.ReadUInt16(); // icon version
        uint length = buf.ReadUInt32();
        return buf.ReadBuffer(length);
    }

    if (width == 0 || height == 0) {
        return null;
    }
    return RgbaToTga(buf, width, height);
}

// Wraps raw RGBA pixels (stored bottom row first) in a TGA file, which
// UI::LoadTexture can read.
MemoryBuffer@ RgbaToTga(MemoryBuffer@ buf, uint width, uint height)
{
    MemoryBuffer@ tga = MemoryBuffer();
    tga.Write(uint8(0));  // id length
    tga.Write(uint8(0));  // no color map
    tga.Write(uint8(2));  // uncompressed true color
    tga.Write(uint8(0)); tga.Write(uint8(0)); tga.Write(uint8(0)); tga.Write(uint8(0)); tga.Write(uint8(0)); // color map spec
    tga.Write(uint16(0)); // x origin
    tga.Write(uint16(0)); // y origin
    tga.Write(uint16(width));
    tga.Write(uint16(height));
    tga.Write(uint8(32)); // bits per pixel
    tga.Write(uint8(8));  // 8 alpha bits, bottom left origin

    uint pixels = width * height;
    for (uint i = 0; i < pixels; i++) {
        uint8 r = buf.ReadUInt8();
        uint8 g = buf.ReadUInt8();
        uint8 b = buf.ReadUInt8();
        uint8 a = buf.ReadUInt8();
        tga.Write(b);
        tga.Write(g);
        tga.Write(r);
        tga.Write(a);
    }
    tga.Seek(0);
    return tga;
}
