array<array<CGameCtnArticleNodeArticle@>@> kindBuckets;
bool inventoryScanned = false;
bool inventoryScanning = false;
uint inventoryScanCount = 0;

void InvalidateInventory()
{
    inventoryScanned = false;
    kindBuckets.RemoveRange(0, kindBuckets.Length);
}

uint CountArticlesOfKind(BlockKind kind)
{
    if (!inventoryScanned || int(kind) >= int(kindBuckets.Length))
    {
        return 0;
    }
    return kindBuckets[int(kind)].Length;
}

void ScanInventoryAsync()
{
    if (inventoryScanned || inventoryScanning)
    {
        while (inventoryScanning)
        {
            yield();
        }
        return;
    }
    auto pluginMapType = GetPluginMap();
    if (pluginMapType is null)
    {
        return;
    }
    inventoryScanning = true;
    inventoryScanCount = 0;

    auto articles = GetInventoryArticles(pluginMapType);
    array<array<CGameCtnArticleNodeArticle@>@> buckets;
    for (int k = 0; k < blockKindCount; k++)
    {
        buckets.InsertLast(array<CGameCtnArticleNodeArticle@>());
    }
    uint64 frameStart = Time::Now;
    for (uint i = 0; i < articles.Length; i++)
    {
        buckets[int(GetArticleKind(articles[i]))].InsertLast(articles[i]);
        inventoryScanCount = i + 1;
        if (Time::Now - frameStart > 8)
        {
            yield();
            frameStart = Time::Now;
            if (cancelRollRequested)
            {
                inventoryScanning = false;
                return;
            }
        }
    }

    kindBuckets = buckets;
    inventoryScanned = true;
    inventoryScanning = false;
}
