// Which row is highlighted (mouse, arrow keys or controller) and which
// block was last selected for placing.
int g_Highlighted = -1;
int g_Selected = -1;
bool g_ScrollToHighlight = false;

// Controller button states from the previous frame, to catch new presses.
bool g_PadUpWasDown = false;
bool g_PadDownWasDown = false;
bool g_PadAWasDown = false;

void ResetSelection()
{
    g_Highlighted = g_Blocks.Length > 0 ? 0 : -1;
    g_Selected = -1;
}

void MoveHighlight(int delta)
{
    int count = int(g_Blocks.Length);
    if (count == 0) {
        return;
    }
    if (g_Highlighted < 0) {
        g_Highlighted = 0;
    } else {
        g_Highlighted = (g_Highlighted + delta + count) % count;
    }
    g_ScrollToHighlight = true;
}

// Makes the block the editor's current block, ready to place.
void SelectBlock(int index)
{
    if (index < 0 || index >= int(g_Blocks.Length)) {
        return;
    }
    auto pmt = GetPluginMap();
    if (pmt is null) {
        return;
    }
    auto block = g_Blocks[index];
    if (block.IsItem) {
        // Items have no cursor model to set, so pick them the way clicking
        // them in the inventory does.
        pmt.PlaceMode = CGameEditorPluginMap::EPlaceMode::Item;
        if (pmt.Inventory !is null) {
            pmt.Inventory.SelectArticle(block.Node);
        }
    } else {
        pmt.PlaceMode = CGameEditorPluginMap::EPlaceMode::Block;
        @pmt.CursorBlockModel = block.Info;
    }
    g_Selected = index;
    g_Highlighted = index;
    ChallengeOnSelected(g_Blocks[index]);
}

// Arrow keys and Enter, while the window has focus.
void HandleKeyboardNavigation()
{
    if (!UI::IsWindowFocused(UI::FocusedFlags::RootAndChildWindows)) {
        return;
    }
    if (UI::IsKeyPressed(UI::Key::UpArrow)) {
        MoveHighlight(-1);
    }
    if (UI::IsKeyPressed(UI::Key::DownArrow)) {
        MoveHighlight(1);
    }
    if (UI::IsKeyPressed(UI::Key::Enter) || UI::IsKeyPressed(UI::Key::KeypadEnter)) {
        SelectBlock(g_Highlighted);
    }
}

// D-pad up and down move the highlight, A selects. Only while the window
// has focus, so the controller still drives the editor otherwise.
void HandleControllerNavigation()
{
    bool focused = UI::IsWindowFocused(UI::FocusedFlags::RootAndChildWindows);

    bool up = false;
    bool down = false;
    bool a = false;
    auto input = GetApp().InputPort;
    if (input !is null) {
        for (uint i = 0; i < input.Script_Pads.Length; i++) {
            auto pad = input.Script_Pads[i];
            if (pad is null || pad.Type == CInputScriptPad::EPadType::Keyboard || pad.Type == CInputScriptPad::EPadType::Mouse) {
                continue;
            }
            up = up || pad.Up > 0;
            down = down || pad.Down > 0;
            a = a || pad.A > 0;
        }
    }

    if (focused && S_ControllerNavigation) {
        if (up && !g_PadUpWasDown) {
            MoveHighlight(-1);
        }
        if (down && !g_PadDownWasDown) {
            MoveHighlight(1);
        }
        if (a && !g_PadAWasDown) {
            SelectBlock(g_Highlighted);
        }
    }

    g_PadUpWasDown = up;
    g_PadDownWasDown = down;
    g_PadAWasDown = a;
}
