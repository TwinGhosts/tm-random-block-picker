const int blockKindCount = 5;

enum BlockKind
{
    Default,
    Decoration,
    Custom,
    CustomItem,
    OfficialItem
}

string BlockKindLabel(BlockKind kind)
{
    switch (kind)
    {
        case BlockKind::Decoration:
            return "\\$9d6Decoration";
        case BlockKind::Custom:
            return "\\$e9fCustom";
        case BlockKind::CustomItem:
            return "\\$fb6Custom item";
        case BlockKind::OfficialItem:
            return "\\$aaaOfficial item";
    }
    return "\\$8cfDefault";
}

bool IsKindEnabled(BlockKind kind)
{
    switch (kind)
    {
        case BlockKind::Decoration:
            return includeDecorations;
        case BlockKind::Custom:
            return includeCustomBlocks;
        case BlockKind::CustomItem:
            return includeCustomItems;
        case BlockKind::OfficialItem:
            return false;
    }
    return includeDefaultBlocks;
}
