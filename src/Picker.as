array<BlockEntry@> g_Blocks;
string g_PickerError;
bool g_Rolling = false;
uint g_PickCursor = 0;

bool CanRoll()
{
    return !g_Rolling && !IsChallengeLocked();
}

void RequestRoll()
{
    if (CanRoll()) {
        startnew(RollAsync);
    }
}

void RollAsync()
{
    if (g_Rolling) {
        return;
    }
    g_Rolling = true;
    uint64 start = Time::Now;
    yield();
    PickRandomBlocks(S_BlockCount);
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

void PickRandomBlocks(int count)
{
    g_PickerError = "";

    BlockEntry@ EMPTY_SLOT = null;

    array<BlockEntry@> slots;
    array<string> taken;
    for (uint i = 0; i < g_Blocks.Length; i++) {
        if (g_Blocks[i].Pinned) {
            while (slots.Length < i) {
                slots.InsertLast(EMPTY_SLOT);
            }
            slots.InsertLast(g_Blocks[i]);
            taken.InsertLast(g_Blocks[i].ArticleName);
        }
    }
    while (int(slots.Length) < count) {
        slots.InsertLast(EMPTY_SLOT);
    }
    g_Blocks.RemoveRange(0, g_Blocks.Length);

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

    SeedForRoll();
    for (int i = int(articles.Length) - 1; i > 0; i--) {
        int j = g_Rng.NextInt(i + 1);
        auto tmp = articles[i];
        @articles[i] = articles[j];
        @articles[j] = tmp;
    }

    const int kindCount = int(BlockKind::OfficialItem) + 1;
    array<array<CGameCtnArticleNodeArticle@>@> buckets;
    for (int k = 0; k < kindCount; k++) {
        buckets.InsertLast(array<CGameCtnArticleNodeArticle@>());
    }
    for (uint i = 0; i < articles.Length; i++) {
        BlockKind kind = GetArticleKind(articles[i]);
        if (IsKindEnabled(kind)) {
            buckets[int(kind)].InsertLast(articles[i]);
        }
    }

    for (int pass = 0; pass < 2; pass++) {
        bool strict = pass == 0;
        array<uint> cursors(kindCount, 0);
        for (uint s = 0; s < slots.Length; s++) {
            if (slots[s] !is null) {
                continue;
            }
            @slots[s] = TakeFromRandomKind(buckets, cursors, taken, strict);
        }
    }

    for (uint s = 0; s < slots.Length; s++) {
        if (slots[s] !is null) {
            g_Blocks.InsertLast(slots[s]);
        }
    }

    if (g_Blocks.Length == 0) {
        g_PickerError = "No blocks match the selected filters.";
        return;
    }

    RememberRoll();
    ChallengeOnRolled();
    ResetSelection();
    startnew(LoadPreviewsAsync);
}

BlockEntry@ TakeFromRandomKind(array<array<CGameCtnArticleNodeArticle@>@>@ buckets, array<uint>@ cursors, array<string>@ taken, bool strict)
{
    array<int> kinds;
    for (int k = 0; k < int(buckets.Length); k++) {
        if (cursors[k] < buckets[k].Length) {
            kinds.InsertLast(k);
        }
    }
    while (kinds.Length > 0) {
        int pick = g_Rng.NextInt(int(kinds.Length));
        int k = kinds[pick];
        g_PickCursor = cursors[k];
        auto block = TakeNextBlock(buckets[k], taken, strict);
        cursors[k] = g_PickCursor;
        if (block !is null) {
            return block;
        }
        kinds.RemoveAt(uint(pick));
    }
    return null;
}

BlockEntry@ TakeNextBlock(array<CGameCtnArticleNodeArticle@>@ articles, array<string>@ taken, bool strict)
{
    while (g_PickCursor < articles.Length) {
        auto node = articles[g_PickCursor];
        g_PickCursor++;

        string rawName = node.Article.Name;
        if (taken.Find(rawName) >= 0 || IsExcluded(rawName)) {
            continue;
        }
        if (strict && !IsSeedFixed() && WasRolledRecently(rawName)) {
            continue;
        }
        if (strict && IsEffectName(rawName) && g_Rng.NextInt(100) >= S_EffectChance) {
            continue;
        }
        BlockKind kind = GetArticleKind(node);
        if (!IsKindEnabled(kind)) {
            continue;
        }
        if (!MatchesTags(g_ShapeTags, rawName) || !MatchesTags(g_SurfaceTags, rawName)) {
            continue;
        }

        auto nod = GetArticleNod(node);
        auto block = cast<CGameCtnBlockInfo>(nod);
        auto item = cast<CGameItemModel>(nod);
        if (block is null && item is null) {
            continue;
        }
        if (block !is null ? !PassesExtraFilters(block, rawName) : !PassesNameFilters(rawName)) {
            continue;
        }
        taken.InsertLast(rawName);
        return BlockEntry(node, kind, block, item);
    }
    return null;
}