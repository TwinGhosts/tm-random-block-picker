const int KIND_COUNT = int(BlockKind::OfficialItem) + 1;
const uint LARGE_INVENTORY = 5000;

array<array<CGameCtnArticleNodeArticle@>@> g_KindBuckets;
bool g_InventoryScanned = false;
bool g_InventoryScanning = false;
uint g_InventoryScanCount = 0;

void InvalidateInventory()
{
    g_InventoryScanned = false;
    g_KindBuckets.RemoveRange(0, g_KindBuckets.Length);
}

uint KindCount(BlockKind kind)
{
    if (!g_InventoryScanned || int(kind) >= int(g_KindBuckets.Length)) {
        return 0;
    }
    return g_KindBuckets[int(kind)].Length;
}

void ScanInventoryAsync()
{
    if (g_InventoryScanned || g_InventoryScanning) {
        while (g_InventoryScanning) {
            yield();
        }
        return;
    }
    auto pmt = GetPluginMap();
    if (pmt is null) {
        return;
    }
    g_InventoryScanning = true;
    g_InventoryScanCount = 0;

    auto articles = GetInventoryArticles(pmt);
    array<array<CGameCtnArticleNodeArticle@>@> buckets;
    for (int k = 0; k < KIND_COUNT; k++) {
        buckets.InsertLast(array<CGameCtnArticleNodeArticle@>());
    }
    uint64 frameStart = Time::Now;
    for (uint i = 0; i < articles.Length; i++) {
        buckets[int(GetArticleKind(articles[i]))].InsertLast(articles[i]);
        g_InventoryScanCount = i + 1;
        if (Time::Now - frameStart > 8) {
            yield();
            frameStart = Time::Now;
            if (g_CancelRoll) {
                g_InventoryScanning = false;
                return;
            }
        }
    }

    g_KindBuckets = buckets;
    g_InventoryScanned = true;
    g_InventoryScanning = false;
}

void RenderLargeInventoryWarning()
{
    if (g_InventoryScanning) {
        UI::TextDisabled("Reading inventory... " + g_InventoryScanCount);
        return;
    }
    uint customBlocks = KindCount(BlockKind::Custom);
    uint customItems = KindCount(BlockKind::CustomItem);
    if (S_IncludeCustom && customBlocks > LARGE_INVENTORY) {
        UI::Text("\\$f44You have " + customBlocks + " custom blocks, rolling might take longer.");
    }
    if (S_IncludeCustomItems && customItems > LARGE_INVENTORY) {
        UI::Text("\\$f44You have " + customItems + " custom items, rolling might take longer.");
    }
}
