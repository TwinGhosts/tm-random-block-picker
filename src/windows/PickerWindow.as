void RenderPickerWindow()
{
    if (!showWindow)
    {
        return;
    }

    UI::SetNextWindowSize(480, 420, UI::Cond::FirstUseEver);
    if (UI::Begin("Random Block Picker", showWindow))
    {
        RenderControlBar();

        if (UI::BeginTabBar("PickerTabs"))
        {
            if (UI::BeginTabItem("Results"))
            {
                RenderResultsTab();
                UI::EndTabItem();
            }
            if (UI::BeginTabItem("Filters"))
            {
                RenderFiltersTab();
                UI::EndTabItem();
            }
            if (UI::BeginTabItem("Roll options"))
            {
                RenderRollOptionsTab();
                UI::EndTabItem();
            }
            EnsureExcludedLoaded();
            if (UI::BeginTabItem("Excluded (" + excludedBlocks.Length + ")###Excluded"))
            {
                RenderExcludedTab();
                UI::EndTabItem();
            }
            UI::EndTabBar();
        }
    }
    UI::End();
}
