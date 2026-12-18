array<BlockEntry@> g_Blocks;
string g_PickerError;

CGameEditorPluginMapMapType@ GetPluginMap()
{
    auto editor = cast<CGameCtnEditorFree>(GetApp().Editor);
    if (editor is null) {
        return null;
    }
    return editor.PluginMapType;
}

// Fills g_Blocks with up to `count` different random blocks from the editor.
void PickRandomBlocks(int count)
{
    g_Blocks.RemoveRange(0, g_Blocks.Length);
    g_PickerError = "";

    auto pmt = GetPluginMap();
    if (pmt is null) {
        g_PickerError = "Open the map editor to pick blocks.";
        return;
    }

    uint total = pmt.BlockModels.Length;
    if (total == 0) {
        g_PickerError = "No blocks found in the editor.";
        return;
    }

    array<uint> used;
    uint wanted = uint(Math::Min(count, int(total)));
    while (g_Blocks.Length < wanted && used.Length < total) {
        uint index = uint(Math::Rand(0, int(total)));
        if (used.Find(index) >= 0) {
            continue;
        }
        used.InsertLast(index);

        auto info = pmt.BlockModels[index];
        if (info is null) {
            continue;
        }
        g_Blocks.InsertLast(BlockEntry(info));
    }
}
