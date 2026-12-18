int CountPlacedModels(const string &in modelName)
{
    auto editor = cast<CGameCtnEditorFree>(GetApp().Editor);
    if (editor is null || editor.Challenge is null)
    {
        return 0;
    }
    auto map = editor.Challenge;
    int count = 0;
    for (uint i = 0; i < map.Blocks.Length; i++)
    {
        auto blockInfo = map.Blocks[i].BlockInfo;
        if (blockInfo !is null && string(blockInfo.Name) == modelName)
        {
            count++;
        }
    }
    for (uint i = 0; i < map.AnchoredObjects.Length; i++)
    {
        auto itemModel = map.AnchoredObjects[i].ItemModel;
        if (itemModel !is null && string(itemModel.Name) == modelName)
        {
            count++;
        }
    }
    return count;
}
