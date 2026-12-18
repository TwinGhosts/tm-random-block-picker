void RenderRollOptionsTab()
{
    UI::SetNextItemWidth(140);
    effectBlockChance = UI::SliderInt("Effect block chance (%)", effectBlockChance, 0, 100);

    UI::SetNextItemWidth(140);
    noRepeatRollCount = UI::SliderInt("No repeats for this many rolls", noRepeatRollCount, 0, 10);

    UI::Separator();
    UI::TextDisabled("Seed");
    RenderSeedControls();

    UI::Separator();
    UI::TextDisabled("Challenge");
    bool challengeChecked = UI::Checkbox("Place the selected block before rolling again", challengeMode);
    if (challengeChecked != challengeMode)
    {
        challengeMode = challengeChecked;
        ChallengeReset();
    }
}
