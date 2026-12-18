array<CGameCtnArticleNodeArticle@> GetInventoryArticles(CGameEditorPluginMapMapType@ pluginMapType)
{
    array<CGameCtnArticleNodeArticle@> result;
    if (pluginMapType is null || pluginMapType.Inventory is null)
    {
        return result;
    }

    auto inventory = pluginMapType.Inventory;
    for (uint i = 0; i < inventory.RootNodes.Length; i++)
    {
        CollectInventoryArticles(inventory.RootNodes[i], result);
    }
    return result;
}

void CollectInventoryArticles(CGameCtnArticleNode@ node, array<CGameCtnArticleNodeArticle@>@ result)
{
    if (node is null)
    {
        return;
    }

    if (node.IsDirectory)
    {
        auto directory = cast<CGameCtnArticleNodeDirectory>(node);
        if (directory is null)
        {
            return;
        }
        for (uint i = 0; i < directory.ChildNodes.Length; i++)
        {
            CollectInventoryArticles(directory.ChildNodes[i], result);
        }
        return;
    }

    auto articleNode = cast<CGameCtnArticleNodeArticle>(node);
    if (articleNode !is null && articleNode.Article !is null && !IsMacroblockArticle(articleNode.Article))
    {
        result.InsertLast(articleNode);
    }
}

CMwNod@ GetArticleObject(CGameCtnArticleNodeArticle@ node)
{
    auto loadedObject = node.Article.LoadedNod;
    if (loadedObject is null)
    {
        @loadedObject = node.GetCollectorNod();
    }
    return loadedObject;
}
