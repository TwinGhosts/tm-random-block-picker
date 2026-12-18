void Main()
{
    print("Random Block Picker loaded.");

    // Pick a fresh set of blocks every time the map editor opens.
    bool wasInEditor = false;
    while (true) {
        bool inEditor = GetPluginMap() !is null;
        if (inEditor && !wasInEditor) {
            // Give the editor a moment to build its inventory.
            sleep(1000);
            PickRandomBlocks(S_BlockCount);
        }
        wasInEditor = inEditor;
        yield();
    }
}

void RenderMenu()
{
    if (UI::MenuItem("Random Block Picker", "", S_ShowWindow)) {
        S_ShowWindow = !S_ShowWindow;
    }
}

void RenderInterface()
{
    RenderBlockListWindow();
}
