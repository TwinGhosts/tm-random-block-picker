BlockKind GetArticleKind(CGameCtnArticleNodeArticle@ node)
{
    auto fidFile = node.Article.CollectorFid;
    if (IsItemArticle(node.Article))
    {
        return IsOfficialItem(node) ? BlockKind::OfficialItem : BlockKind::CustomItem;
    }
    if (fidFile !is null)
    {
        string fullName = fidFile.FullFileName;
        if (fullName.EndsWith("_CustomBlock"))
        {
            return BlockKind::Custom;
        }
        if (!fidFile.IsReadOnly && fullName != "<virtual>" && !fullName.StartsWith("<fake>"))
        {
            return BlockKind::Custom;
        }
    }

    if (HasParentFolderStartingWith(node, "deco"))
    {
        return BlockKind::Decoration;
    }
    if (string(node.Article.Name).ToLower().StartsWith("deco"))
    {
        return BlockKind::Decoration;
    }
    return BlockKind::Default;
}

bool IsOfficialItem(CGameCtnArticleNodeArticle@ node)
{
    auto fidFile = node.Article.CollectorFid;
    if (fidFile !is null && string(fidFile.FullFileName) == "<virtual>")
    {
        return true;
    }
    auto parent = node.ParentNode;
    while (parent !is null)
    {
        if (string(parent.Name).ToLower() == "official")
        {
            return true;
        }
        @parent = parent.ParentNode;
    }
    return false;
}

bool HasParentFolderStartingWith(CGameCtnArticleNodeArticle@ node, const string &in prefix)
{
    auto parent = node.ParentNode;
    while (parent !is null)
    {
        if (string(parent.Name).ToLower().StartsWith(prefix))
        {
            return true;
        }
        @parent = parent.ParentNode;
    }
    return false;
}
