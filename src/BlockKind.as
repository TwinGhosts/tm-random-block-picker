// What sort of block an inventory article is, used by the filters.
enum BlockKind
{
    Default,
    Decoration,
    Custom,
    // Custom and club items from the Items inventory.
    CustomItem,
    // Official items are never rolled.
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

// Works out the kind without loading the block, so filtering stays fast.
BlockKind GetArticleKind(CGameCtnArticleNodeArticle@ node)
{
    auto fid = node.Article.CollectorFid;
    if (IsItemArticle(node.Article)) {
        return IsOfficialItem(node) ? BlockKind::OfficialItem : BlockKind::CustomItem;
    }
    if (fid !is null) {
        string fullName = fid.FullFileName;
        // Custom blocks get a generated "_CustomBlock" file name, and any
        // block loaded from the user's own folders is custom too.
        if (fullName.EndsWith("_CustomBlock")) {
            return BlockKind::Custom;
        }
        if (!fid.IsReadOnly && fullName != "<virtual>" && !fullName.StartsWith("<fake>")) {
            return BlockKind::Custom;
        }
    }

    // Official decoration blocks sit in an inventory folder named Deco...
    auto parent = node.ParentNode;
    while (parent !is null) {
        if (string(parent.Name).ToLower().StartsWith("deco")) {
            return BlockKind::Decoration;
        }
        @parent = parent.ParentNode;
    }

    // ...and their names start with Deco as well.
    if (string(node.Article.Name).ToLower().StartsWith("deco")) {
        return BlockKind::Decoration;
    }
    return BlockKind::Default;
}

// Official items live in the "Official" folder of the Items inventory and
// come from the game packs. Club and custom items are everything else.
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