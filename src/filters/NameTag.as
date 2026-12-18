class NameTag
{
    string label;
    string keyword;
    bool enabled = false;

    NameTag()
    {
    }

    NameTag(const string &in tagLabel, const string &in tagKeyword)
    {
        label = tagLabel;
        keyword = tagKeyword;
    }

    bool Matches(const string &in blockName) const
    {
        return blockName.Contains(keyword);
    }
}
