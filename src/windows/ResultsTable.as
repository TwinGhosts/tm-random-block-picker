const vec4 highlightColor = vec4(0.30f, 0.50f, 0.95f, 0.35f);
const vec4 selectedColor = vec4(0.30f, 0.80f, 0.40f, 0.35f);

vec2 lastMousePosition;

void RenderResultsTable()
{
    HandleKeyboardNavigation();
    HandleControllerNavigation();

    vec2 tableMin = UI::GetCursorScreenPos();
    vec2 tableMax = tableMin + UI::GetContentRegionAvail();
    vec2 mousePosition = UI::GetMousePos();
    bool mouseInTable = mousePosition.x >= tableMin.x && mousePosition.x <= tableMax.x
        && mousePosition.y >= tableMin.y && mousePosition.y <= tableMax.y;
    bool mouseMoved = mousePosition.x != lastMousePosition.x || mousePosition.y != lastMousePosition.y;
    lastMousePosition = mousePosition;
    bool leftClicked = UI::IsMouseClicked(UI::MouseButton::Left);
    bool rightClicked = UI::IsMouseClicked(UI::MouseButton::Right);

    int tableFlags = UI::TableFlags::RowBg | UI::TableFlags::BordersInnerH | UI::TableFlags::ScrollY;
    if (!UI::BeginTable("blocks", 3, tableFlags))
    {
        return;
    }

    UI::TableSetupColumn("Preview", UI::TableColumnFlags::WidthFixed, float(previewSize + 8));
    UI::TableSetupColumn("Block", UI::TableColumnFlags::WidthStretch);
    UI::TableSetupColumn("Action", UI::TableColumnFlags::WidthFixed, 130);

    for (uint i = 0; i < pickedBlocks.Length; i++)
    {
        auto block = pickedBlocks[i];
        int index = int(i);
        UI::PushID(index);
        UI::TableNextRow();

        bool hovered = mouseInTable && !contextMenuOpen
            && mousePosition.y >= block.rowTop && mousePosition.y < block.rowBottom;
        if (hovered)
        {
            if (mouseMoved)
            {
                highlightedIndex = index;
            }
            if (rightClicked)
            {
                OpenRowContextMenu(index);
            }
            if (leftClicked && mousePosition.x < block.actionLeft)
            {
                SelectBlock(index);
            }
        }

        if (index == selectedIndex)
        {
            UI::TableSetBgColor(UI::TableBgTarget::RowBg1, selectedColor);
        }
        else if (index == highlightedIndex)
        {
            UI::TableSetBgColor(UI::TableBgTarget::RowBg1, highlightColor);
        }

        UI::TableNextColumn();
        float rowTop = UI::GetCursorScreenPos().y;
        if (index == highlightedIndex && scrollToHighlight)
        {
            UI::SetScrollHereY(0.5f);
            scrollToHighlight = false;
        }
        RenderBlockPreview(block);
        float rowBottom = UI::GetCursorScreenPos().y;

        UI::TableNextColumn();
        RenderBlockDetails(block, index);
        rowBottom = Math::Max(rowBottom, UI::GetCursorScreenPos().y);

        UI::TableNextColumn();
        RenderRowActions(block, index, rowTop, rowBottom);

        block.rowTop = rowTop;
        block.rowBottom = rowBottom;
        UI::PopID();
    }

    UI::EndTable();
    RenderRowContextMenu();
}

void RenderBlockDetails(BlockEntry@ block, int index)
{
    if (numberKeysSelect && index < 9)
    {
        UI::TextDisabled(tostring(index + 1));
        UI::SameLine();
    }
    UI::Text(block.name);
    if (block.pageName.Length > 0)
    {
        UI::TextDisabled(block.pageName);
    }
    UI::Text(BlockKindLabel(block.kind));
}
