array<BlockEntry@> g_Blocks;
string g_PickerError;
bool g_Rolling = false;
bool g_CancelRoll = false;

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
    while (!g_CancelRoll && Time::Now - start < 300) {
        yield();
    }
    g_Rolling = false;
    g_CancelRoll = false;
}

void CancelRoll()
{
    if (g_Rolling) {
        g_CancelRoll = true;
    }
}

CGameEditorPluginMapMapType@ GetPluginMap()
{
    auto editor = cast<CGameCtnEditorFree>(GetApp().Editor);
    if (editor is null) {
        return null;
    }
    return editor.PluginMapType;
}

const int MAX_TRIES_PER_KIND = 300;

void PickRandomBlocks(int count)
{
    g_PickerError = "";
    g_CancelRoll = false;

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

    if (GetPluginMap() is null) {
        g_Blocks.RemoveRange(0, g_Blocks.Length);
        g_PickerError = "Open the map editor to pick blocks.";
        return;
    }

    ScanInventoryAsync();
    if (g_CancelRoll) {
        return;
    }
    if (!g_InventoryScanned) {
        g_Blocks.RemoveRange(0, g_Blocks.Length);
        g_PickerError = "Open the map editor to pick blocks.";
        return;
    }

    SeedForRoll();
    g_PickFrameStart = Time::Now;
    for (int pass = 0; pass < 2; pass++) {
        bool strict = pass == 0;
        array<dictionary@> tried;
        for (int k = 0; k < KIND_COUNT; k++) {
            tried.InsertLast(dictionary());
        }
        for (uint s = 0; s < slots.Length; s++) {
            if (slots[s] !is null) {
                continue;
            }
            @slots[s] = TakeFromRandomKind(tried, taken, strict);
            if (g_CancelRoll) {
                return;
            }
        }
    }

    g_Blocks.RemoveRange(0, g_Blocks.Length);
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

uint64 g_PickFrameStart = 0;

bool PickYield()
{
    if (Time::Now - g_PickFrameStart > 8) {
        yield();
        g_PickFrameStart = Time::Now;
    }
    return g_CancelRoll;
}

BlockEntry@ TakeFromRandomKind(array<dictionary@>@ tried, array<string>@ taken, bool strict)
{
    array<int> kinds;
    for (int k = 0; k < KIND_COUNT; k++) {
        if (IsKindEnabled(BlockKind(k)) && tried[k].GetSize() < g_KindBuckets[k].Length) {
            kinds.InsertLast(k);
        }
    }
    while (kinds.Length > 0) {
        int pick = g_Rng.NextInt(int(kinds.Length));
        int k = kinds[pick];
        auto block = TakeFromKind(BlockKind(k), tried[k], taken, strict);
        if (block !is null || g_CancelRoll) {
            return block;
        }
        kinds.RemoveAt(uint(pick));
    }
    return null;
}

BlockEntry@ TakeFromKind(BlockKind kind, dictionary@ tried, array<string>@ taken, bool strict)
{
    auto bucket = g_KindBuckets[int(kind)];
    for (int attempt = 0; attempt < MAX_TRIES_PER_KIND; attempt++) {
        if (tried.GetSize() >= bucket.Length || PickYield()) {
            return null;
        }
        uint index = uint(g_Rng.NextInt(int(bucket.Length)));
        string key = tostring(index);
        if (tried.Exists(key)) {
            continue;
        }
        tried.Set(key, true);
        auto block = TryArticle(bucket[index], kind, taken, strict);
        if (block !is null) {
            return block;
        }
    }
    return null;
}

BlockEntry@ TryArticle(CGameCtnArticleNodeArticle@ node, BlockKind kind, array<string>@ taken, bool strict)
{
    string rawName = node.Article.Name;
    if (taken.Find(rawName) >= 0 || IsExcluded(rawName)) {
        return null;
    }
    if (strict && !IsSeedFixed() && WasRolledRecently(rawName)) {
        return null;
    }
    if (strict && IsEffectName(rawName) && g_Rng.NextInt(100) >= S_EffectChance) {
        return null;
    }
    if (!MatchesTags(g_ShapeTags, rawName) || !MatchesTags(g_SurfaceTags, rawName)) {
        return null;
    }

    auto nod = GetArticleNod(node);
    auto block = cast<CGameCtnBlockInfo>(nod);
    auto item = cast<CGameItemModel>(nod);
    if (block is null && item is null) {
        return null;
    }
    if (block !is null ? !PassesExtraFilters(block, rawName) : !PassesNameFilters(rawName)) {
        return null;
    }
    taken.InsertLast(rawName);
    return BlockEntry(node, kind, block, item);
}