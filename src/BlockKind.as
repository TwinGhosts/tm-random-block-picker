// What sort of block an inventory article is, used by the filters.
enum BlockKind
{
    Default,
    Decoration,
    Custom
}

string BlockKindLabel(BlockKind kind)
{
    switch (kind) {
        case BlockKind::Decoration: return "\\$9d6Decoration";
        case BlockKind::Custom: return "\\$e9fCustom";
    }
    return "\\$8cfDefault";
}

bool IsKindEnabled(BlockKind kind)
{
    switch (kind) {
        case BlockKind::Decoration: return S_IncludeDecoration;
        case BlockKind::Custom: return S_IncludeCustom;
    }
    return S_IncludeDefault;
}

// Works out the kind without loading the block, so filtering stays fast.
BlockKind GetArticleKind(CGameCtnArticleNodeArticle@ node)
{
    auto fid = node.Article.CollectorFid;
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
