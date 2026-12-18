uint iconGeneration = 0;

void LoadPreviewsAsync()
{
    uint generation = ++iconGeneration;
    array<BlockEntry@> blocks = pickedBlocks;
    for (uint i = 0; i < blocks.Length; i++)
    {
        if (generation != iconGeneration)
        {
            return;
        }
        auto block = blocks[i];
        if (block.iconLoaded)
        {
            continue;
        }
        try
        {
            @block.preview = LoadBlockIcon(block.fidFile);
        }
        catch
        {
            warn("Could not load icon for " + block.name + ": " + getExceptionInfo());
        }
        block.iconLoaded = true;
        yield();
    }
}

UI::Texture@ LoadBlockIcon(CSystemFidFile@ fidFile)
{
    if (fidFile is null)
    {
        return null;
    }

    string path = GetReadablePath(fidFile);
    if (path.Length == 0 || !IO::FileExists(path))
    {
        trace("No readable file for " + fidFile.FileName);
        return null;
    }

    IO::File file(path, IO::FileMode::Read);
    MemoryBuffer@ fileBuffer = file.Read(file.Size());
    file.Close();

    MemoryBuffer@ imageBuffer = ReadIconImage(fileBuffer);
    if (imageBuffer is null)
    {
        trace("No icon in the header of " + path);
        return null;
    }

    auto texture = UI::LoadTexture(imageBuffer);
    if (texture is null || texture.GetSize().x <= 0)
    {
        return null;
    }
    return texture;
}
