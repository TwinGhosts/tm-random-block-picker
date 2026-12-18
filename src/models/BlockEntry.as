class BlockEntry
{
    CGameCtnBlockInfo@ blockInfo;
    CGameItemModel@ itemModel;
    CGameCtnArticleNodeArticle@ articleNode;
    CSystemFidFile@ fidFile;
    UI::Texture@ preview;
    BlockKind kind;
    string name;
    string pageName;
    string articleName;
    bool iconLoaded = false;
    bool pinned = false;
    float rowTop = 0;
    float rowBottom = 0;
    float actionLeft = 0;

    BlockEntry(CGameCtnArticleNodeArticle@ node, BlockKind entryKind, CGameCtnBlockInfo@ info, CGameItemModel@ model)
    {
        @articleNode = node;
        @blockInfo = info;
        @itemModel = model;
        @fidFile = node.Article.CollectorFid;
        articleName = node.Article.Name;
        kind = entryKind;

        string displayName = node.Article.NameOrDisplayName;
        if (displayName.Length == 0)
        {
            displayName = info !is null ? string(info.Name) : string(model.Name);
        }
        name = PrettyBlockName(displayName);
        pageName = info !is null ? string(info.PageName) : string(model.PageName);
    }

    bool get_isItem() const
    {
        return itemModel !is null;
    }

    string get_modelName() const
    {
        return blockInfo !is null ? string(blockInfo.Name) : string(itemModel.Name);
    }

    string get_initials() const
    {
        if (name.Length == 0)
        {
            return "?";
        }
        return name.SubStr(0, Math::Min(2, int(name.Length))).ToUpper();
    }
}
