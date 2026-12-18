void RenderSeedControls()
{
    useSeed = UI::Checkbox("Use seed", useSeed);
    UI::SameLine();
    UI::SetNextItemWidth(140);
    seedText = UI::InputText("##seed", seedText);
    if (UI::IsItemHovered())
    {
        UI::SetTooltip("Friends with the same seed, filters and blocks get the same roll.");
    }

    if (lastSeed.Length > 0)
    {
        UI::SameLine();
        UI::TextDisabled("Last seed: " + lastSeed);
        UI::SameLine();
        if (UI::Button(Icons::Clipboard + "##copyseed"))
        {
            IO::SetClipboard(lastSeed);
        }
        if (UI::IsItemHovered())
        {
            UI::SetTooltip("Copy seed");
        }
    }
}
