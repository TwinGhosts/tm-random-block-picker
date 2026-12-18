void Main()
{
    print("Random Block Picker loaded.");
    LoadTagSettings();

    // Pick a fresh set of blocks every time the map editor opens.
    bool wasInEditor = false;
    uint64 lastTick = 0;
    while (true) {
        bool inEditor = GetPluginMap() !is null;
        if (inEditor && !wasInEditor) {
            // A new editor session starts with Roll unlocked.
            ChallengeReset();
            // Give the editor a moment to build its inventory.
            sleep(1000);
            RollAsync();
        }
        wasInEditor = inEditor;

        // Check a few times a second whether the challenge block is placed.
        if (inEditor && Time::Now - lastTick > 250) {
            lastTick = Time::Now;
            ChallengeTick();
        }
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
