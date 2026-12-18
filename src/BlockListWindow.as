void RenderBlockListWindow()
{
    if (!S_ShowWindow) {
        return;
    }

    UI::SetNextWindowSize(480, 420, UI::Cond::FirstUseEver);
    if (UI::Begin("Random Block Picker", S_ShowWindow)) {
        RenderControls();

        // Extra options live in their own tabs so the results stay roomy.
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

// Big spinner in the middle of the content area while rolling.
void RenderContentSpinner()
{
    const float size = 48;
    vec2 avail = UI::GetContentRegionAvail();
    vec2 pos = UI::GetCursorPos();
    UI::SetCursorPos(pos + vec2(Math::Max(0.0f, (avail.x - size) / 2.0f), Math::Max(0.0f, (avail.y - size) / 2.0f)));
    Spinner(size);
}

// Roll button, result count and the block type filters.
void RenderControls()
{
    // Big green Roll button.
    UI::PushStyleColor(UI::Col::Button, vec4(0.16f, 0.62f, 0.28f, 1.0f));
    UI::PushStyleColor(UI::Col::ButtonHovered, vec4(0.20f, 0.74f, 0.34f, 1.0f));
    UI::PushStyleColor(UI::Col::ButtonActive, vec4(0.12f, 0.50f, 0.22f, 1.0f));
    // As tall as the two lines of options next to it.
    float rollHeight = UI::GetFrameHeight() * 2.0f + UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).y;
    UI::BeginDisabled(!CanRoll());
    bool roll = UI::Button("Roll (" + tostring(S_RollKey) + ")", vec2(140, rollHeight));
    UI::EndDisabled();
    UI::PopStyleColor(3);
    if (roll) {
        RequestRoll();
    }

    // Results on the top line, filters below it, both right of Roll.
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

    RenderChallengeStatus();
}

const vec4 HIGHLIGHT_COLOR = vec4(0.30f, 0.50f, 0.95f, 0.35f);
const vec4 SELECTED_COLOR = vec4(0.30f, 0.80f, 0.40f, 0.35f);

vec2 g_LastMouse;

void RenderBlockTable()
{
    HandleKeyboardNavigation();
    HandleControllerNavigation();

    // Horizontal extent of the table on screen, for mouse hover checks.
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

        // Hover uses the row's position from the previous frame, which is
        // where the mouse actually is on screen.
        bool hovered = mouseInTable && !g_ContextMenuOpen
            && mouse.y >= block.RowTop && mouse.y < block.RowBottom;
        if (hovered) {
            // Only follow the mouse when it moves, so it doesn't fight the
            // arrow keys or controller.
            if (mouseMoved) {
                g_Highlighted = index;
            }
            // Clicks on the buttons are handled by the buttons themselves.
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
        // Show which number key selects this row.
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
        // Center the button vertically against the preview and text we just
        // drew, and keep it right aligned in its cell. Screen coordinates
        // keep this correct when the table is scrolled.
        const float buttonWidth = 72;
        vec2 cell = UI::GetCursorScreenPos();
        float contentHeight = bottom - top - UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).y;
        float offsetY = Math::Max(0.0f, (contentHeight - UI::GetFrameHeight()) / 2.0f);
        const float pinWidth = 30;
        float spacing = UI::GetStyleVarVec2(UI::StyleVar::ItemSpacing).x;
        float offsetX = Math::Max(0.0f, UI::GetContentRegionAvail().x - pinWidth - spacing - buttonWidth - 12);
        UI::SetCursorScreenPos(vec2(cell.x + offsetX, top + offsetY));

        // Pin keeps this block when rolling again.
        // Read the state once: the click flips it, and the color pop must
        // match the push.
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
        // Game icons are stored bottom row first, so flip them upright.
        UI::Image(block.Preview, size, vec2(0, 1), vec2(1, 0));
        return;
    }

    // Spinner while the icon loads, letters when the block has none.
    if (!block.IconLoaded) {
        Spinner(size.x);
        return;
    }
    UI::BeginDisabled();
    UI::Button(block.Initials, size);
    UI::EndDisabled();
}
