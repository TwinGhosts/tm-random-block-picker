array<BlockEntry@> g_Blocks;
string g_PickerError;
bool g_Rolling = false;
// Position in the shuffled article list while picking.
uint g_PickCursor = 0;
// Debug counters for custom blocks that get dropped during a roll.
int g_CustomNoBlock = 0;
int g_CustomFiltered = 0;

// Whether a new roll may start right now.
bool CanRoll()
{
    return !g_Rolling && !IsChallengeLocked();
}

// Starts a roll from the button or the hotkey.
void RequestRoll()
{
    if (CanRoll()) {
        startnew(RollAsync);
    }
}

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
// player's editor inventory. Pinned blocks keep their place.
void PickRandomBlocks(int count)
{
    g_PickerError = "";

    BlockEntry@ EMPTY_SLOT = null;

    // Keep pinned entries at the same row, and drop the rest.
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

    // Shuffle the article list, then take blocks from the front until we
    // have enough. Items and macroblocks are skipped.
    SeedForRoll();
    for (int i = int(articles.Length) - 1; i > 0; i--) {
        int j = g_Rng.NextInt(i + 1);
        auto tmp = articles[i];
        @articles[i] = articles[j];
        @articles[j] = tmp;
    }

    // Sort the shuffled articles by kind. Each row first picks one of the
    // ticked kinds evenly, then a block of that kind, so the few custom
    // blocks aren't drowned out by hundreds of official ones.
    array<array<CGameCtnArticleNodeArticle@>@> buckets;
    for (int k = 0; k < 3; k++) {
        buckets.InsertLast(array<CGameCtnArticleNodeArticle@>());
    }
    for (uint i = 0; i < articles.Length; i++) {
        BlockKind kind = GetArticleKind(articles[i]);
        if (IsKindEnabled(kind)) {
            buckets[int(kind)].InsertLast(articles[i]);
        }
    }

    trace("Roll pool: " + articles.Length + " articles, default " + buckets[0].Length + ", decoration " + buckets[1].Length + ", custom " + buckets[2].Length);
    g_CustomNoBlock = 0;
    g_CustomFiltered = 0;

    // First pass skips soft rejects like recently rolled blocks. If that
    // leaves rows empty, a second pass allows them after all.
    for (int pass = 0; pass < 2; pass++) {
        bool strict = pass == 0;
        array<uint> cursors = {0, 0, 0};
        for (uint s = 0; s < slots.Length; s++) {
            if (slots[s] !is null) {
                continue;
            }
            @slots[s] = TakeFromRandomKind(buckets, cursors, taken, strict);
        }
    }

    trace("Custom blocks dropped: " + g_CustomNoBlock + " did not load as a block, " + g_CustomFiltered + " removed by filters");

    // Close the gaps when there weren't enough blocks to fill every row.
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

// Picks one of the kinds that still has blocks left, evenly, and takes the
// next block from it. Kinds that run dry are dropped and another is tried.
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

// Walks the shuffled articles from g_PickCursor and returns the first block that
// passes every filter and isn't already in the list, or null. With
// strict, blocks from recent rolls are skipped too.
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
        // Effect blocks only make it through some of the time.
        if (strict && IsEffectName(rawName) && g_Rng.NextInt(100) >= S_EffectChance) {
            continue;
        }
        // Check the name based filters first, so we don't load blocks we
        // won't show.
        BlockKind kind = GetArticleKind(node);
        if (!IsKindEnabled(kind)) {
            continue;
        }
        if (!MatchesTags(g_ShapeTags, rawName) || !MatchesTags(g_SurfaceTags, rawName)) {
            continue;
        }

        auto block = GetArticleBlock(node);
        if (block is null) {
            if (kind == BlockKind::Custom) {
                g_CustomNoBlock++;
                if (g_CustomNoBlock <= 3) {
                    auto nod = node.Article.LoadedNod;
                    trace("Custom article without block: " + rawName + " loaded nod: " + (nod is null ? "none" : (cast<CGameItemModel>(nod) !is null ? "item model" : "other")));
                }
            }
            continue;
        }
        if (!PassesExtraFilters(block, rawName)) {
            if (kind == BlockKind::Custom) {
                g_CustomFiltered++;
            }
            continue;
        }
        taken.InsertLast(rawName);
        return BlockEntry(block, rawName, string(node.Article.NameOrDisplayName), node.Article.CollectorFid, kind);
    }
    return null;
}