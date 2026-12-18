[Setting category="Hotkeys" name="Roll hotkey"]
VirtualKey S_RollKey = VirtualKey::F6;

[Setting category="Hotkeys" name="Number keys 1 to 9 select a result" description="While the picker window is shown. The editor won't see these key presses."]
bool S_NumberKeysSelect = true;

UI::InputBlocking OnKeyPress(bool down, VirtualKey key)
{
    if (!down || GetPluginMap() is null) {
        return UI::InputBlocking::DoNothing;
    }
    if (UI::WantCaptureKeyboard()) {
        return UI::InputBlocking::DoNothing;
    }

    if (key == S_RollKey) {
        RequestRoll();
        return UI::InputBlocking::Block;
    }

    if (S_NumberKeysSelect && S_ShowWindow) {
        int index = NumberKeyIndex(key);
        if (index >= 0 && index < int(g_Blocks.Length)) {
            SelectBlock(index);
            g_ScrollToHighlight = true;
            return UI::InputBlocking::Block;
        }
    }
    return UI::InputBlocking::DoNothing;
}

int NumberKeyIndex(VirtualKey key)
{
    int k = int(key);
    if (k >= int(VirtualKey::N1) && k <= int(VirtualKey::N9)) {
        return k - int(VirtualKey::N1);
    }
    if (k >= int(VirtualKey::Numpad1) && k <= int(VirtualKey::Numpad9)) {
        return k - int(VirtualKey::Numpad1);
    }
    return -1;
}
