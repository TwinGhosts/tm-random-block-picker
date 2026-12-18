void RenderChallengeStatus()
{
    if (!challengeMode)
    {
        return;
    }
    UI::Text("\\$fd6Challenge\\$z  Placed: " + challengePlacedCount);
    UI::SameLine();
    if (!challengeWaiting)
    {
        UI::TextDisabled("Roll when you're ready.");
    }
    else if (challengeTarget.Length == 0)
    {
        UI::TextDisabled("Select a result, then place it to unlock Roll.");
    }
    else
    {
        UI::TextDisabled("Place " + PrettyBlockName(challengeTarget) + " to unlock Roll.");
    }
    if (challengeWaiting)
    {
        UI::SameLine();
        if (UI::Button("Skip"))
        {
            ChallengeReset();
        }
    }
    UI::SameLine();
    if (UI::Button("Reset count"))
    {
        challengePlacedCount = 0;
    }
}
