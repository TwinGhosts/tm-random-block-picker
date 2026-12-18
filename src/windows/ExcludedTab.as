void RenderExcludedTab()
{
    EnsureExcludedLoaded();
    if (excludedBlocks.Length == 0)
    {
        UI::TextDisabled("Right click a result to exclude it.");
        return;
    }

    if (UI::Button("Clear all"))
    {
        ClearExcluded();
    }
    array<string> excludedNames = excludedBlocks;
    for (uint i = 0; i < excludedNames.Length; i++)
    {
        UI::PushID("ex" + i);
        if (UI::Button(Icons::Times))
        {
            UnexcludeBlock(excludedNames[i]);
        }
        UI::SameLine();
        UI::Text(PrettyBlockName(excludedNames[i]));
        UI::PopID();
    }
}
