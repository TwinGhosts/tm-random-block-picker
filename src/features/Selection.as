int highlightedIndex = -1;
int selectedIndex = -1;
bool scrollToHighlight = false;

void ResetSelection()
{
    highlightedIndex = pickedBlocks.Length > 0 ? 0 : -1;
    selectedIndex = -1;
}

void MoveHighlight(int direction)
{
    int count = int(pickedBlocks.Length);
    if (count == 0)
    {
        return;
    }
    if (highlightedIndex < 0)
    {
        highlightedIndex = 0;
    }
    else
    {
        highlightedIndex = (highlightedIndex + direction + count) % count;
    }
    scrollToHighlight = true;
}

void SelectBlock(int index)
{
    if (index < 0 || index >= int(pickedBlocks.Length))
    {
        return;
    }
    auto pluginMapType = GetPluginMap();
    if (pluginMapType is null)
    {
        return;
    }
    auto block = pickedBlocks[index];
    if (block.isItem)
    {
        pluginMapType.PlaceMode = CGameEditorPluginMap::EPlaceMode::Item;
        if (pluginMapType.Inventory !is null)
        {
            pluginMapType.Inventory.SelectArticle(block.articleNode);
        }
    }
    else
    {
        pluginMapType.PlaceMode = CGameEditorPluginMap::EPlaceMode::Block;
        @pluginMapType.CursorBlockModel = block.blockInfo;
    }
    selectedIndex = index;
    highlightedIndex = index;
    ChallengeOnSelected(pickedBlocks[index]);
}
