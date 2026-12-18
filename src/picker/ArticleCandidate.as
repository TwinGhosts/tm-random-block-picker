BlockEntry@ TryArticle(CGameCtnArticleNodeArticle@ node, BlockKind kind, array<string>@ takenNames, bool strict)
{
    string rawName = node.Article.Name;
    if (takenNames.Find(rawName) >= 0 || IsExcluded(rawName))
    {
        return null;
    }
    if (strict && !IsSeedFixed() && WasRolledRecently(rawName))
    {
        return null;
    }
    if (strict && IsEffectName(rawName) && randomGenerator.NextInt(100) >= effectBlockChance)
    {
        return null;
    }
    if (!MatchesTags(shapeTags, rawName) || !MatchesTags(surfaceTags, rawName))
    {
        return null;
    }

    auto loadedObject = GetArticleObject(node);
    auto blockInfo = cast<CGameCtnBlockInfo>(loadedObject);
    auto itemModel = cast<CGameItemModel>(loadedObject);
    if (blockInfo is null && itemModel is null)
    {
        return null;
    }
    bool passes = blockInfo !is null ? PassesBlockFilters(blockInfo, rawName) : PassesNameFilters(rawName);
    if (!passes)
    {
        return null;
    }
    takenNames.InsertLast(rawName);
    return BlockEntry(node, kind, blockInfo, itemModel);
}
