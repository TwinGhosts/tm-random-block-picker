class BlockEntry
{
    CGameCtnBlockInfo@ Info;
    string Name;
    string PageName;
    BlockKind Kind;
    UI::Texture@ Preview;
    CSystemFidFile@ Fid;
    bool IconLoaded = false;
    string ArticleName;
    bool Pinned = false;

    float RowTop = 0;
    float RowBottom = 0;
    float ActionLeft = 0;

    CGameItemModel@ Item;
    CGameCtnArticleNodeArticle@ Node;

    BlockEntry(CGameCtnArticleNodeArticle@ node, BlockKind kind, CGameCtnBlockInfo@ info, CGameItemModel@ item)
    {
        @Node = node;
        @Info = info;
        @Item = item;
        ArticleName = node.Article.Name;
        @Fid = node.Article.CollectorFid;
        Kind = kind;

        string displayName = node.Article.NameOrDisplayName;
        if (displayName.Length == 0) {
            displayName = info !is null ? string(info.Name) : string(item.Name);
        }
        Name = PrettyBlockName(displayName);
        PageName = info !is null ? string(info.PageName) : string(item.PageName);
    }

    bool get_IsItem() const
    {
        return Item !is null;
    }

    string get_ModelName() const
    {
        return Info !is null ? string(Info.Name) : string(Item.Name);
    }

    string get_Initials() const
    {
        if (Name.Length == 0) {
            return "?";
        }
        return Name.SubStr(0, Math::Min(2, int(Name.Length))).ToUpper();
    }
}
