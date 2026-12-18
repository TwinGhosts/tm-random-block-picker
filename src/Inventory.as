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
    if (article !is null && article.Article !is null && !IsMacroblockArticle(article.Article)) {
        result.InsertLast(article);
    }
}

// Checks the file name, so we can sort articles without loading them.
bool ArticleFileEndsWith(CGameCtnArticle@ article, const string &in suffix)
{
    auto fid = article.CollectorFid;
    if (fid is null) {
        return false;
    }
    return string(fid.FileName).ToLower().EndsWith(suffix);
}

bool IsItemArticle(CGameCtnArticle@ article)
{
    return ArticleFileEndsWith(article, ".item.gbx");
}

bool IsMacroblockArticle(CGameCtnArticle@ article)
{
    return ArticleFileEndsWith(article, ".macroblock.gbx");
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

// Loads the block or item model behind an inventory article.
CMwNod@ GetArticleNod(CGameCtnArticleNodeArticle@ node)
{
    auto nod = node.Article.LoadedNod;
    if (nod is null) {
        @nod = node.GetCollectorNod();
    }
    return nod;
}

// Returns the block behind an inventory article, or null for items,
// macroblocks and anything else that is not a block.
CGameCtnBlockInfo@ GetArticleBlock(CGameCtnArticleNodeArticle@ node)
{
    return cast<CGameCtnBlockInfo>(GetArticleNod(node));
}
