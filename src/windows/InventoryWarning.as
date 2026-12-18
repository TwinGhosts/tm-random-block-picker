const uint largeInventoryThreshold = 5000;

void RenderInventoryWarning()
{
    if (inventoryScanning)
    {
        UI::TextDisabled("Reading inventory... " + inventoryScanCount);
        return;
    }
    uint customBlockCount = CountArticlesOfKind(BlockKind::Custom);
    uint customItemCount = CountArticlesOfKind(BlockKind::CustomItem);
    if (includeCustomBlocks && customBlockCount > largeInventoryThreshold)
    {
        UI::Text("\\$f44You have " + customBlockCount + " custom blocks, rolling might take longer.");
    }
    if (includeCustomItems && customItemCount > largeInventoryThreshold)
    {
        UI::Text("\\$f44You have " + customItemCount + " custom items, rolling might take longer.");
    }
}
