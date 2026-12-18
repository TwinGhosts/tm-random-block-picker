const float selectButtonWidth = 72;
const float pinButtonWidth = 30;
const float actionRightMargin = 12;

void RenderRowActions(BlockEntry@ block, int index, float rowTop, float rowBottom)
{
    vec2 cellPosition = UI::GetCursorScreenPos();
    float contentHeight = rowBottom - rowTop - UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).y;
    float offsetY = Math::Max(0.0f, (contentHeight - UI::GetFrameHeight()) / 2.0f);
    float spacing = UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).x;
    float offsetX = Math::Max(0.0f, UI::GetContentRegionAvail().x - pinButtonWidth - spacing - selectButtonWidth - actionRightMargin);
    UI::SetCursorScreenPos(vec2(cellPosition.x + offsetX, rowTop + offsetY));

    RenderPinButton(block);

    UI::SameLine();
    if (UI::Button(index == selectedIndex ? "Selected" : "Select", vec2(selectButtonWidth, 0)))
    {
        SelectBlock(index);
    }

    block.actionLeft = cellPosition.x;
}

void RenderPinButton(BlockEntry@ block)
{
    bool pinned = block.pinned;
    if (pinned)
    {
        UI::PushStyleColor(UI::Col::Button, vec4(0.85f, 0.60f, 0.15f, 1.0f));
    }
    bool pinClicked = UI::Button((pinned ? Icons::Lock : Icons::Unlock) + "##pin", vec2(pinButtonWidth, 0));
    if (pinned)
    {
        UI::PopStyleColor();
    }
    if (UI::IsItemHovered())
    {
        UI::SetTooltip(pinned ? "Pinned: kept when you roll again" : "Pin to keep this block when you roll again");
    }
    if (pinClicked)
    {
        block.pinned = !pinned;
    }
}
