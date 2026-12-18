UI::InputBlocking OnKeyPress(bool down, VirtualKey key)
{
    if (!down || GetPluginMap() is null)
    {
        return UI::InputBlocking::DoNothing;
    }
    if (UI::WantCaptureKeyboard())
    {
        return UI::InputBlocking::DoNothing;
    }

    if (key == rollHotkey)
    {
        RequestRoll();
        return UI::InputBlocking::Block;
    }

    if (numberKeysSelect && showWindow)
    {
        int index = NumberKeyIndex(key);
        if (index >= 0 && index < int(pickedBlocks.Length))
        {
            SelectBlock(index);
            scrollToHighlight = true;
            return UI::InputBlocking::Block;
        }
    }
    return UI::InputBlocking::DoNothing;
}

int NumberKeyIndex(VirtualKey key)
{
    int keyCode = int(key);
    if (keyCode >= int(VirtualKey::N1) && keyCode <= int(VirtualKey::N9))
    {
        return keyCode - int(VirtualKey::N1);
    }
    if (keyCode >= int(VirtualKey::Numpad1) && keyCode <= int(VirtualKey::Numpad9))
    {
        return keyCode - int(VirtualKey::Numpad1);
    }
    return -1;
}
