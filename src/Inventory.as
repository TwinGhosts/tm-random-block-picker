// Collects the block articles from the map editor inventory, so we only
// pick blocks the player can actually place.
void CollectInventoryArticles(CGameCtnArticleNode@ node, array<CGameCtnArticleNodeArticle@>@ result)
{
    if (node is null) {
        return;
    }

    if (node.IsDirectory) {
        auto dir = cast<CGameCtnArticleNodeDirectory>(node);
        if (dir is null) {
            return;
        }
        for (uint i = 0; i < dir.ChildNodes.Length; i++) {
            CollectInventoryArticles(dir.ChildNodes[i], result);
        }
        return;
    }

    auto article = cast<CGameCtnArticleNodeArticle>(node);
    if (article !is null && article.Article !is null && !IsItemOrMacroblock(article.Article)) {
        result.InsertLast(article);
    }
}

// Checks the file name so we can skip items and macroblocks without
// loading them.
bool IsItemOrMacroblock(CGameCtnArticle@ article)
{
    auto fid = article.CollectorFid;
    if (fid is null) {
        return false;
    }
    string fileName = string(fid.FileName).ToLower();
    return fileName.EndsWith(".item.gbx") || fileName.EndsWith(".macroblock.gbx");
}

array<CGameCtnArticleNodeArticle@> GetInventoryArticles(CGameEditorPluginMapMapType@ pmt)
{
    array<CGameCtnArticleNodeArticle@> result;
    if (pmt is null || pmt.Inventory is null) {
        return result;
    }

    auto inventory = pmt.Inventory;
    for (uint i = 0; i < inventory.RootNodes.Length; i++) {
        CollectInventoryArticles(inventory.RootNodes[i], result);
    }
    return result;
}

// Returns the block behind an inventory article, or null for items,
// macroblocks and anything else that is not a block.
CGameCtnBlockInfo@ GetArticleBlock(CGameCtnArticleNodeArticle@ node)
{
    auto nod = node.Article.LoadedNod;
    if (nod is null) {
        @nod = node.GetCollectorNod();
    }
    return cast<CGameCtnBlockInfo>(nod);
}
