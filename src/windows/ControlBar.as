const float rollButtonWidth = 140;

void RenderControlBar()
{
    float rollHeight = UI::GetFrameHeight() * 2.0f + UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).y;
    if (isRolling)
    {
        RenderCancelButton(rollHeight);
    }
    else
    {
        RenderRollButton(rollHeight);
    }

    UI::SameLine();
    UI::BeginGroup();
    UI::SetNextItemWidth(100);
    resultCount = Math::Clamp(UI::InputInt("Results", resultCount), 1, 25);

    includeDefaultBlocks = UI::Checkbox("Default Blocks", includeDefaultBlocks);
    UI::SameLine();
    includeDecorations = UI::Checkbox("Decorations", includeDecorations);
    UI::SameLine();
    includeCustomBlocks = UI::Checkbox("Custom Blocks", includeCustomBlocks);
    UI::SameLine();
    includeCustomItems = UI::Checkbox("Custom Items", includeCustomItems);
    UI::EndGroup();

    RenderInventoryWarning();
    RenderChallengeStatus();
}

void RenderRollButton(float height)
{
    UI::PushStyleColor(UI::Col::Button, vec4(0.16f, 0.62f, 0.28f, 1.0f));
    UI::PushStyleColor(UI::Col::ButtonHovered, vec4(0.20f, 0.74f, 0.34f, 1.0f));
    UI::PushStyleColor(UI::Col::ButtonActive, vec4(0.12f, 0.50f, 0.22f, 1.0f));
    UI::BeginDisabled(!CanRoll());
    bool rollClicked = UI::Button("Roll (" + tostring(rollHotkey) + ")", vec2(rollButtonWidth, height));
    UI::EndDisabled();
    UI::PopStyleColor(3);
    if (rollClicked)
    {
        RequestRoll();
    }
}

void RenderCancelButton(float height)
{
    UI::PushStyleColor(UI::Col::Button, vec4(0.70f, 0.20f, 0.20f, 1.0f));
    UI::PushStyleColor(UI::Col::ButtonHovered, vec4(0.82f, 0.26f, 0.26f, 1.0f));
    UI::PushStyleColor(UI::Col::ButtonActive, vec4(0.58f, 0.15f, 0.15f, 1.0f));
    bool cancelClicked = UI::Button("Cancel roll", vec2(rollButtonWidth, height));
    UI::PopStyleColor(3);
    if (cancelClicked)
    {
        CancelRoll();
    }
}
