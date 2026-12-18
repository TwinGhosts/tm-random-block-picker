const float contentSpinnerSize = 48;

void RenderResultsTab()
{
    if (isRolling)
    {
        RenderContentSpinner();
    }
    else if (pickerError.Length > 0)
    {
        UI::TextDisabled(pickerError);
    }
    else if (pickedBlocks.Length == 0)
    {
        UI::TextDisabled("No blocks picked yet.");
    }
    else
    {
        RenderResultsTable();
    }
}

void RenderContentSpinner()
{
    vec2 available = UI::GetContentRegionAvail();
    vec2 position = UI::GetCursorPos();
    float offsetX = Math::Max(0.0f, (available.x - contentSpinnerSize) / 2.0f);
    float offsetY = Math::Max(0.0f, (available.y - contentSpinnerSize) / 2.0f);
    UI::SetCursorPos(position + vec2(offsetX, offsetY));
    Spinner(contentSpinnerSize);
}
