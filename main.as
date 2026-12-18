const uint64 challengeTickInterval = 250;

void Main()
{
    bool wasInEditor = false;
    uint64 lastChallengeTick = 0;

    print("TG - Random Block Picker loaded.");
    LoadTagSettings();

    while (true)
    {
        bool inEditor = GetPluginMap() !is null;
        if (inEditor && !wasInEditor)
        {
            ChallengeReset();
            InvalidateInventory();
            sleep(1000);
            RollAsync();
        }
        wasInEditor = inEditor;

        if (inEditor && Time::Now - lastChallengeTick > challengeTickInterval)
        {
            lastChallengeTick = Time::Now;
            ChallengeTick();
        }
        yield();
    }
}

void RenderMenu()
{
    if (UI::MenuItem("TG - Random Block Picker", "", showWindow))
    {
        showWindow = !showWindow;
    }
}

void RenderInterface()
{
    RenderPickerWindow();
}
