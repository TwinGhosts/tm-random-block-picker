// One block shown in the list, with the fields we read from the game.
class BlockEntry
{
    CGameCtnBlockInfo@ Info;
    string Name;
    string PageName;
    BlockKind Kind;
    UI::Texture@ Preview;
    CSystemFidFile@ Fid;
    bool IconLoaded = false;
    // Inventory name, used to recognise the same block across rolls.
    string ArticleName;
    // Pinned blocks stay in the list when rolling again.
    bool Pinned = false;

    // Screen position of the row from the last frame, for mouse hover.
    float RowTop = 0;
    float RowBottom = 0;
    float ActionLeft = 0;

    // Set for items instead of Info. Node is the inventory entry, used to
    // select items the same way clicking them in the inventory does.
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

    // The name the game uses for this block or item.
    string get_ModelName() const
    {
        return Info !is null ? string(Info.Name) : string(Item.Name);
    }

    // Two letter label used while there is no preview image.
    string get_Initials() const
    {
        if (Name.Length == 0) {
            return "?";
        }
        return Name.SubStr(0, Math::Min(2, int(Name.Length))).ToUpper();
    }
}
