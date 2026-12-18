array<NameTag@> shapeTags =
{
    NameTag("Road", "Road"),
    NameTag("Platform", "Platform"),
    NameTag("Open zone", "Open"),
    NameTag("Track wall", "TrackWall"),
    NameTag("Deco wall", "DecoWall"),
    NameTag("Water", "Water")
};

array<NameTag@> surfaceTags =
{
    NameTag("Tech", "Tech"),
    NameTag("Dirt", "Dirt"),
    NameTag("Ice", "Ice"),
    NameTag("Grass", "Grass"),
    NameTag("Plastic", "Plastic"),
    NameTag("Sausage", "Bump")
};

bool MatchesTags(array<NameTag@>@ tags, const string &in blockName)
{
    bool anyEnabled = false;
    for (uint i = 0; i < tags.Length; i++)
    {
        if (!tags[i].enabled)
        {
            continue;
        }
        anyEnabled = true;
        if (tags[i].Matches(blockName))
        {
            return true;
        }
    }
    return !anyEnabled;
}
