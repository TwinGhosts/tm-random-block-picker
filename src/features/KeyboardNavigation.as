void HandleKeyboardNavigation()
{
    if (!UI::IsWindowFocused(UI::FocusedFlags::RootAndChildWindows))
    {
        return;
    }
    if (UI::IsKeyPressed(UI::Key::UpArrow))
    {
        MoveHighlight(-1);
    }
    if (UI::IsKeyPressed(UI::Key::DownArrow))
    {
        MoveHighlight(1);
    }
    if (UI::IsKeyPressed(UI::Key::Enter) || UI::IsKeyPressed(UI::Key::KeypadEnter))
    {
        SelectBlock(highlightedIndex);
    }
}
