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

CMwNod@ GetArticleNod(CGameCtnArticleNodeArticle@ node)
{
    auto nod = node.Article.LoadedNod;
    if (nod is null) {
        @nod = node.GetCollectorNod();
    }
    return nod;
}

CGameCtnBlockInfo@ GetArticleBlock(CGameCtnArticleNodeArticle@ node)
{
    return cast<CGameCtnBlockInfo>(GetArticleNod(node));
}
