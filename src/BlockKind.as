enum BlockKind
{
    Default,
    Decoration,
    Custom,
    CustomItem,
    OfficialItem
}

string BlockKindLabel(BlockKind kind)
{
    switch (kind) {
        case BlockKind::Decoration: return "\\$9d6Decoration";
        case BlockKind::Custom: return "\\$e9fCustom";
        case BlockKind::CustomItem: return "\\$fb6Custom item";
        case BlockKind::OfficialItem: return "\\$aaaOfficial item";
    }
    return "\\$8cfDefault";
}

bool IsKindEnabled(BlockKind kind)
{
    switch (kind) {
        case BlockKind::Decoration: return S_IncludeDecoration;
        case BlockKind::Custom: return S_IncludeCustom;
        case BlockKind::CustomItem: return S_IncludeCustomItems;
        case BlockKind::OfficialItem: return false;
    }
    return S_IncludeDefault;
}

BlockKind GetArticleKind(CGameCtnArticleNodeArticle@ node)
{
    auto fid = node.Article.CollectorFid;
    if (IsItemArticle(node.Article)) {
        return IsOfficialItem(node) ? BlockKind::OfficialItem : BlockKind::CustomItem;
    }
    if (fid !is null) {
        string fullName = fid.FullFileName;
        if (fullName.EndsWith("_CustomBlock")) {
            return BlockKind::Custom;
        }
        if (!fid.IsReadOnly && fullName != "<virtual>" && !fullName.StartsWith("<fake>")) {
            return BlockKind::Custom;
        }
    }

    auto parent = node.ParentNode;
    while (parent !is null) {
        if (string(parent.Name).ToLower().StartsWith("deco")) {
            return BlockKind::Decoration;
        }
        @parent = parent.ParentNode;
    }

    if (string(node.Article.Name).ToLower().StartsWith("deco")) {
        return BlockKind::Decoration;
    }
    return BlockKind::Default;
}

bool IsOfficialItem(CGameCtnArticleNodeArticle@ node)
{
    auto fid = node.Article.CollectorFid;
    if (fid !is null && string(fid.FullFileName) == "<virtual>") {
        return true;
    }
    auto parent = node.ParentNode;
    while (parent !is null) {
        if (string(parent.Name).ToLower() == "official") {
            return true;
        }
        @parent = parent.ParentNode;
    }
    return false;
}