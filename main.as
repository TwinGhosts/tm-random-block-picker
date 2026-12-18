void Main()
{
    print("TG - Random Block Picker loaded.");
    LoadTagSettings();

    bool wasInEditor = false;
    uint64 lastTick = 0;
    while (true) {
        bool inEditor = GetPluginMap() !is null;
        if (inEditor && !wasInEditor) {
            ChallengeReset();
            InvalidateInventory();
            sleep(1000);
            RollAsync();
        }
        wasInEditor = inEditor;

        if (inEditor && Time::Now - lastTick > 250) {
            lastTick = Time::Now;
            ChallengeTick();
        }
        yield();
    }
}

void RenderMenu()
{
    if (UI::MenuItem("TG - Random Block Picker", "", S_ShowWindow)) {
        S_ShowWindow = !S_ShowWindow;
    }
}

void RenderInterface()
{
    RenderBlockListWindow();
}
