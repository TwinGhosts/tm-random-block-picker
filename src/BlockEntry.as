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

    BlockEntry(CGameCtnBlockInfo@ info, const string &in articleName, const string &in displayName, CSystemFidFile@ fid, BlockKind kind)
    {
        @Info = info;
        ArticleName = articleName;
        @Fid = fid;
        Kind = kind;
        Name = PrettyBlockName(displayName.Length > 0 ? displayName : string(info.Name));
        PageName = string(info.PageName);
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
