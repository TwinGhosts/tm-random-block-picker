void RenderFiltersTab()
{
    UI::TextDisabled("Skip");
    skipEffectBlocks = UI::Checkbox("Effect blocks", skipEffectBlocks);
    UI::SameLine();
    skipCheckpoints = UI::Checkbox("Checkpoints", skipCheckpoints);
    UI::SameLine();
    skipStartFinish = UI::Checkbox("Start/finish", skipStartFinish);
    UI::SameLine();
    skipPenaltyBlocks = UI::Checkbox("Penalty", skipPenaltyBlocks);

    UI::Separator();
    UI::TextDisabled("Shape (none ticked = all)");
    RenderTagCheckboxes(shapeTags);
    UI::TextDisabled("Surface (none ticked = all)");
    RenderTagCheckboxes(surfaceTags);
}

void RenderTagCheckboxes(array<NameTag@>@ tags)
{
    bool changed = false;
    for (uint i = 0; i < tags.Length; i++)
    {
        if (i > 0)
        {
            UI::SameLine();
        }
        bool checked = UI::Checkbox(tags[i].label + "##" + tags[i].keyword, tags[i].enabled);
        if (checked != tags[i].enabled)
        {
            tags[i].enabled = checked;
            changed = true;
        }
    }
    if (changed)
    {
        SaveTagSettings();
    }
}
