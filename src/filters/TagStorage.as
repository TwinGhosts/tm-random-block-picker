string TagsToString(array<NameTag@>@ tags)
{
    array<string> enabledKeywords;
    for (uint i = 0; i < tags.Length; i++)
    {
        if (tags[i].enabled)
        {
            enabledKeywords.InsertLast(tags[i].keyword);
        }
    }
    return JoinStrings(enabledKeywords, ",");
}

void TagsFromString(array<NameTag@>@ tags, const string &in savedText)
{
    auto keywords = savedText.Split(",");
    for (uint i = 0; i < tags.Length; i++)
    {
        tags[i].enabled = keywords.Find(tags[i].keyword) >= 0;
    }
}

void LoadTagSettings()
{
    TagsFromString(shapeTags, savedShapeTags);
    TagsFromString(surfaceTags, savedSurfaceTags);
}

void SaveTagSettings()
{
    savedShapeTags = TagsToString(shapeTags);
    savedSurfaceTags = TagsToString(surfaceTags);
}
