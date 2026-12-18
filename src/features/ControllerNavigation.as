bool padUpWasDown = false;
bool padDownWasDown = false;
bool padAWasDown = false;

void HandleControllerNavigation()
{
    bool focused = UI::IsWindowFocused(UI::FocusedFlags::RootAndChildWindows);
    bool upPressed = false;
    bool downPressed = false;
    bool aPressed = false;

    auto inputPort = GetApp().InputPort;
    if (inputPort !is null)
    {
        for (uint i = 0; i < inputPort.Script_Pads.Length; i++)
        {
            auto gamepad = inputPort.Script_Pads[i];
            if (gamepad is null || gamepad.Type == CInputScriptPad::EPadType::Keyboard || gamepad.Type == CInputScriptPad::EPadType::Mouse)
            {
                continue;
            }
            upPressed = upPressed || gamepad.Up > 0;
            downPressed = downPressed || gamepad.Down > 0;
            aPressed = aPressed || gamepad.A > 0;
        }
    }

    if (focused && controllerNavigation)
    {
        if (upPressed && !padUpWasDown)
        {
            MoveHighlight(-1);
        }
        if (downPressed && !padDownWasDown)
        {
            MoveHighlight(1);
        }
        if (aPressed && !padAWasDown)
        {
            SelectBlock(highlightedIndex);
        }
    }

    padUpWasDown = upPressed;
    padDownWasDown = downPressed;
    padAWasDown = aPressed;
}
