int contextRowIndex = -1;
bool contextMenuPending = false;
bool contextMenuOpen = false;

void OpenRowContextMenu(int index)
{
    contextRowIndex = index;
    contextMenuPending = true;
}

void RenderRowContextMenu()
{
    if (contextMenuPending)
    {
        contextMenuPending = false;
        UI::OpenPopup("BlockRowMenu");
    }
    contextMenuOpen = UI::BeginPopup("BlockRowMenu");
    if (!contextMenuOpen)
    {
        return;
    }
    if (contextRowIndex >= 0 && contextRowIndex < int(pickedBlocks.Length))
    {
        auto block = pickedBlocks[contextRowIndex];
        UI::TextDisabled(block.name);
        UI::Separator();
        if (UI::MenuItem("Select"))
        {
            SelectBlock(contextRowIndex);
        }
        if (UI::MenuItem(block.pinned ? "Unpin" : "Pin"))
        {
            block.pinned = !block.pinned;
        }
        if (UI::MenuItem("Exclude from future rolls"))
        {
            ExcludeRow(contextRowIndex);
        }
    }
    else
    {
        UI::CloseCurrentPopup();
    }
    UI::EndPopup();
}
