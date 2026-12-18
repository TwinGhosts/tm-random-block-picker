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

    BlockEntry(CGameCtnBlockInfo@ info, const string &in displayName, CSystemFidFile@ fid, BlockKind kind)
    {
        @Info = info;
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
