array<BlockEntry@> g_Blocks;
string g_PickerError;
bool g_Rolling = false;

// Rolls in a coroutine so the window can show a spinner meanwhile.
void RollAsync()
{
    if (g_Rolling) {
        return;
    }
    g_Rolling = true;
    uint64 start = Time::Now;
    yield();
    PickRandomBlocks(S_BlockCount);
    // Keep the spinner up briefly so a fast roll still feels like one.
    while (Time::Now - start < 300) {
        yield();
    }
    g_Rolling = false;
}

CGameEditorPluginMapMapType@ GetPluginMap()
{
    auto editor = cast<CGameCtnEditorFree>(GetApp().Editor);
    if (editor is null) {
        return null;
    }
    return editor.PluginMapType;
}

// Fills g_Blocks with up to `count` different random blocks from the
// player's editor inventory.
void PickRandomBlocks(int count)
{
    g_Blocks.RemoveRange(0, g_Blocks.Length);
    g_PickerError = "";

    auto pmt = GetPluginMap();
    if (pmt is null) {
        g_PickerError = "Open the map editor to pick blocks.";
        return;
    }

    auto articles = GetInventoryArticles(pmt);
    if (articles.Length == 0) {
        g_PickerError = "No blocks found in your inventory.";
        return;
    }

    // Shuffle the article list, then take blocks from the front until we
    // have enough. Items and macroblocks are skipped.
    for (int i = int(articles.Length) - 1; i > 0; i--) {
        int j = Math::Rand(0, i + 1);
        auto tmp = articles[i];
        @articles[i] = articles[j];
        @articles[j] = tmp;
    }

    string chainKey = "";
    for (uint i = 0; i < articles.Length && int(g_Blocks.Length) < count; i++) {
        // Check the name based filters first, so we don't load blocks we
        // won't show.
        BlockKind kind = GetArticleKind(articles[i]);
        if (!IsKindEnabled(kind)) {
            continue;
        }
        string rawName = articles[i].Article.Name;
        if (!MatchesTags(g_ShapeTags, rawName) || !MatchesTags(g_SurfaceTags, rawName)) {
            continue;
        }

        string key = "";
        if (S_ChainBlocks) {
            key = GetConnectionKey(rawName);
            if (key.Length == 0 || (chainKey.Length > 0 && key != chainKey)) {
                continue;
            }
        }

        auto block = GetArticleBlock(articles[i]);
        if (block is null || !PassesExtraFilters(block, rawName)) {
            continue;
        }
        chainKey = key;
        g_Blocks.InsertLast(BlockEntry(block, string(articles[i].Article.NameOrDisplayName), articles[i].Article.CollectorFid, kind));
    }

    if (g_Blocks.Length == 0) {
        g_PickerError = "No blocks match the selected filters.";
        return;
    }

    ResetSelection();
    startnew(LoadPreviewsAsync);
}
