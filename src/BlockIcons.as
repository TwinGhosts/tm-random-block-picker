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
        // Pinned blocks kept from an earlier roll already have their icon.
        if (block.IconLoaded) {
            continue;
        }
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
        trace("No icon in the header of " + path);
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
    string fileName = fid.FileName;

    // Custom blocks show up under a generated fake folder with a
    // "_CustomBlock" suffix. The real file sits in the user's Trackmania
    // folder, under Blocks or Items.
    if (fullName.EndsWith("_CustomBlock")) {
        return FindCustomBlockFile(fullName);
    }

    if (!fid.IsReadOnly && fullName != "<virtual>" && !fullName.StartsWith("<fake>") && IO::FileExists(fullName)) {
        return fullName;
    }

    // Official blocks: extract from the game packs to OpenplanetNext/Extract,
    // keeping the folder layout below GameData.
    string extracted = GetExtractPath(fid);
    string onDisk = FindExtractedCopy(extracted, fileName);
    if (onDisk.Length == 0) {
        Fids::Extract(fid);
        onDisk = FindExtractedCopy(extracted, fileName);
    }
    if (onDisk.Length > 0) {
        return onDisk;
    }

    // The layout guess was wrong, so look for the file by name.
    string found = FindExtractedFile(fileName);
    if (found.Length == 0) {
        string folderName = fid.ParentFolder is null ? "none" : string(fid.ParentFolder.FullDirName);
        trace("Extracted " + fileName + " but could not find it at " + extracted + " (game folder: " + folderName + ")");
    }
    return found;
}

// Official block files report "<virtual>" as their full name, so we rebuild
// the path by walking up the parent folders until we reach GameData.
string GetExtractPath(CSystemFidFile@ fid)
{
    string rel = fid.FileName;
    auto folder = fid.ParentFolder;
    while (folder !is null) {
        string name = folder.DirName;
        if (name.Length > 0) {
            rel = name + "/" + rel;
        }
        if (name.ToLower() == "gamedata") {
            return IO::FromDataFolder("Extract/" + rel);
        }
        @folder = folder.ParentFolder;
    }

    // No GameData folder above it, so fall back on the full name.
    string normalized = string(fid.FullFileName).Replace("\\", "/");
    int ix = normalized.IndexOf("GameData/");
    if (ix < 0) {
        return "";
    }
    return IO::FromDataFolder("Extract/" + normalized.SubStr(ix));
}

// Fids::Extract does not always write to the path we expect. For official
// blocks it makes an empty folder named after the file and writes the file
// next to it with the name doubled, e.g. "X.EDClassic.GbxX.EDClassic.Gbx".
string FindExtractedCopy(const string &in expected, const string &in fileName)
{
    if (expected.Length == 0) {
        return "";
    }
    array<string> candidates = {
        expected,
        expected + fileName,
        expected + "/" + fileName
    };
    for (uint i = 0; i < candidates.Length; i++) {
        if (IO::FileExists(candidates[i])) {
            return candidates[i];
        }
    }
    return "";
}

string FindExtractedFile(const string &in fileName)
{
    string root = IO::FromDataFolder("Extract");
    if (!IO::FolderExists(root)) {
        return "";
    }
    auto files = IO::IndexFolder(root, true);
    string suffix = "/" + fileName.ToLower();
    string suffixBack = "\\" + fileName.ToLower();
    for (uint i = 0; i < files.Length; i++) {
        string lower = files[i].ToLower();
        if (lower.EndsWith(suffix) || lower.EndsWith(suffixBack)) {
            return files[i];
        }
    }
    return "";
}

string FindCustomBlockFile(const string &in fullName)
{
    string path = fullName.Replace("/", "\\");
    path = path.SubStr(0, path.Length - 12);

    // Everything after "UserDrive\" is relative to the user's Trackmania
    // folder, sometimes with an extra "Stadium\" in front.
    int ix = path.IndexOf("UserDrive\\");
    if (ix < 0) {
        return "";
    }
    string rel = path.SubStr(ix + 10);
    if (rel.StartsWith("Stadium\\")) {
        rel = rel.SubStr(8);
    }

    array<string> candidates = {
        IO::FromUserGameFolder(rel),
        IO::FromUserGameFolder("Blocks\\" + rel),
        IO::FromUserGameFolder("Items\\" + rel)
    };
    for (uint i = 0; i < candidates.Length; i++) {
        if (IO::FileExists(candidates[i])) {
            return candidates[i];
        }
    }
    trace("Could not find custom block file for " + fullName);
    return "";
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

// Wraps raw RGBA pixels in a TGA file, which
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
    tga.Write(uint8(0x28)); // 8 alpha bits, top left origin, so it is flipped like the WebP icons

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
