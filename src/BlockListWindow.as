void RenderBlockListWindow()
{
    if (!S_ShowWindow) {
        return;
    }

    UI::SetNextWindowSize(480, 420, UI::Cond::FirstUseEver);
    if (UI::Begin("Random Block Picker", S_ShowWindow)) {
        RenderControls();

        if (UI::BeginTabBar("PickerTabs")) {
            if (UI::BeginTabItem("Results")) {
                RenderResultsTab();
                UI::EndTabItem();
            }
            if (UI::BeginTabItem("Filters")) {
                RenderFiltersTab();
                UI::EndTabItem();
            }
            if (UI::BeginTabItem("Roll options")) {
                RenderRollOptionsTab();
                UI::EndTabItem();
            }
            EnsureExcludedLoaded();
            if (UI::BeginTabItem("Excluded (" + g_Excluded.Length + ")###Excluded")) {
                RenderExcludedTab();
                UI::EndTabItem();
            }
            UI::EndTabBar();
        }
    }
    UI::End();
}

void RenderResultsTab()
{
    if (g_Rolling) {
        RenderContentSpinner();
    } else if (g_PickerError.Length > 0) {
        UI::TextDisabled(g_PickerError);
    } else if (g_Blocks.Length == 0) {
        UI::TextDisabled("No blocks picked yet.");
    } else {
        RenderBlockTable();
    }
}

void RenderContentSpinner()
{
    const float size = 48;
    vec2 avail = UI::GetContentRegionAvail();
    vec2 pos = UI::GetCursorPos();
    UI::SetCursorPos(pos + vec2(Math::Max(0.0f, (avail.x - size) / 2.0f), Math::Max(0.0f, (avail.y - size) / 2.0f)));
    Spinner(size);
}

void RenderControls()
{
    float rollHeight = UI::GetFrameHeight() * 2.0f + UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).y;
    if (g_Rolling) {
        UI::PushStyleColor(UI::Col::Button, vec4(0.70f, 0.20f, 0.20f, 1.0f));
        UI::PushStyleColor(UI::Col::ButtonHovered, vec4(0.82f, 0.26f, 0.26f, 1.0f));
        UI::PushStyleColor(UI::Col::ButtonActive, vec4(0.58f, 0.15f, 0.15f, 1.0f));
        bool cancel = UI::Button("Cancel roll", vec2(140, rollHeight));
        UI::PopStyleColor(3);
        if (cancel) {
            CancelRoll();
        }
    } else {
        UI::PushStyleColor(UI::Col::Button, vec4(0.16f, 0.62f, 0.28f, 1.0f));
        UI::PushStyleColor(UI::Col::ButtonHovered, vec4(0.20f, 0.74f, 0.34f, 1.0f));
        UI::PushStyleColor(UI::Col::ButtonActive, vec4(0.12f, 0.50f, 0.22f, 1.0f));
        UI::BeginDisabled(!CanRoll());
        bool roll = UI::Button("Roll (" + tostring(S_RollKey) + ")", vec2(140, rollHeight));
        UI::EndDisabled();
        UI::PopStyleColor(3);
        if (roll) {
            RequestRoll();
        }
    }

    UI::SameLine();
    UI::BeginGroup();
    UI::SetNextItemWidth(100);
    S_BlockCount = Math::Clamp(UI::InputInt("Results", S_BlockCount), 1, 25);

    S_IncludeDefault = UI::Checkbox("Default Blocks", S_IncludeDefault);
    UI::SameLine();
    S_IncludeDecoration = UI::Checkbox("Decorations", S_IncludeDecoration);
    UI::SameLine();
    S_IncludeCustom = UI::Checkbox("Custom Blocks", S_IncludeCustom);
    UI::SameLine();
    S_IncludeCustomItems = UI::Checkbox("Custom Items", S_IncludeCustomItems);
    UI::EndGroup();

    RenderLargeInventoryWarning();
    RenderChallengeStatus();
}

const vec4 HIGHLIGHT_COLOR = vec4(0.30f, 0.50f, 0.95f, 0.35f);
const vec4 SELECTED_COLOR = vec4(0.30f, 0.80f, 0.40f, 0.35f);

vec2 g_LastMouse;

void RenderBlockTable()
{
    HandleKeyboardNavigation();
    HandleControllerNavigation();

    vec2 tableMin = UI::GetCursorScreenPos();
    vec2 tableMax = tableMin + UI::GetContentRegionAvail();
    vec2 mouse = UI::GetMousePos();
    bool mouseInTable = mouse.x >= tableMin.x && mouse.x <= tableMax.x
        && mouse.y >= tableMin.y && mouse.y <= tableMax.y;
    bool mouseMoved = mouse.x != g_LastMouse.x || mouse.y != g_LastMouse.y;
    g_LastMouse = mouse;
    bool clicked = UI::IsMouseClicked(UI::MouseButton::Left);
    bool rightClicked = UI::IsMouseClicked(UI::MouseButton::Right);

    int flags = UI::TableFlags::RowBg | UI::TableFlags::BordersInnerH | UI::TableFlags::ScrollY;
    if (!UI::BeginTable("blocks", 3, flags)) {
        return;
    }

    UI::TableSetupColumn("Preview", UI::TableColumnFlags::WidthFixed, float(S_PreviewSize + 8));
    UI::TableSetupColumn("Block", UI::TableColumnFlags::WidthStretch);
    UI::TableSetupColumn("Action", UI::TableColumnFlags::WidthFixed, 130);

    for (uint i = 0; i < g_Blocks.Length; i++) {
        auto block = g_Blocks[i];
        int index = int(i);
        UI::PushID(index);
        UI::TableNextRow();

        bool hovered = mouseInTable && !g_ContextMenuOpen
            && mouse.y >= block.RowTop && mouse.y < block.RowBottom;
        if (hovered) {
            if (mouseMoved) {
                g_Highlighted = index;
            }
            if (rightClicked) {
                OpenRowContextMenu(index);
            }
            if (clicked && mouse.x < block.ActionLeft) {
                SelectBlock(index);
            }
        }

        if (index == g_Selected) {
            UI::TableSetBgColor(UI::TableBgTarget::RowBg1, SELECTED_COLOR);
        } else if (index == g_Highlighted) {
            UI::TableSetBgColor(UI::TableBgTarget::RowBg1, HIGHLIGHT_COLOR);
        }

        UI::TableNextColumn();
        float top = UI::GetCursorScreenPos().y;
        if (index == g_Highlighted && g_ScrollToHighlight) {
            UI::SetScrollHereY(0.5f);
            g_ScrollToHighlight = false;
        }
        RenderPreview(block);
        float bottom = UI::GetCursorScreenPos().y;

        UI::TableNextColumn();
        if (S_NumberKeysSelect && index < 9) {
            UI::TextDisabled(tostring(index + 1));
            UI::SameLine();
        }
        UI::Text(block.Name);
        if (block.PageName.Length > 0) {
            UI::TextDisabled(block.PageName);
        }
        UI::Text(BlockKindLabel(block.Kind));
        bottom = Math::Max(bottom, UI::GetCursorScreenPos().y);

        UI::TableNextColumn();
        const float buttonWidth = 72;
        vec2 cell = UI::GetCursorScreenPos();
        float contentHeight = bottom - top - UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).y;
        float offsetY = Math::Max(0.0f, (contentHeight - UI::GetFrameHeight()) / 2.0f);
        const float pinWidth = 30;
        float spacing = UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).x;
        float offsetX = Math::Max(0.0f, UI::GetContentRegionAvail().x - pinWidth - spacing - buttonWidth - 12);
        UI::SetCursorScreenPos(vec2(cell.x + offsetX, top + offsetY));

        bool pinned = block.Pinned;
        if (pinned) {
            UI::PushStyleColor(UI::Col::Button, vec4(0.85f, 0.60f, 0.15f, 1.0f));
        }
        bool pinClicked = UI::Button((pinned ? Icons::Lock : Icons::Unlock) + "##pin", vec2(pinWidth, 0));
        if (pinned) {
            UI::PopStyleColor();
        }
        if (UI::IsItemHovered()) {
            UI::SetTooltip(pinned ? "Pinned: kept when you roll again" : "Pin to keep this block when you roll again");
        }
        if (pinClicked) {
            block.Pinned = !pinned;
        }

        UI::SameLine();
        if (UI::Button(index == g_Selected ? "Selected" : "Select", vec2(buttonWidth, 0))) {
            SelectBlock(index);
        }

        block.ActionLeft = cell.x;
        block.RowTop = top;
        block.RowBottom = bottom;
        UI::PopID();
    }

    UI::EndTable();
    RenderRowContextMenu();
}

void RenderPreview(BlockEntry@ block)
{
    vec2 size = vec2(float(S_PreviewSize), float(S_PreviewSize));
    if (block.Preview !is null) {
        UI::Image(block.Preview, size, vec2(0, 1), vec2(1, 0));
        return;
    }

    if (!block.IconLoaded) {
        Spinner(size.x);
        return;
    }
    UI::BeginDisabled();
    UI::Button(block.Initials, size);
    UI::EndDisabled();
}
