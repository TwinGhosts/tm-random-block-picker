void Main()
{
    print("Random Block Picker loaded.");
}

void RenderMenu()
{
    if (UI::MenuItem("Random Block Picker", "", S_ShowWindow)) {
        S_ShowWindow = !S_ShowWindow;
    }
}

void RenderInterface()
{
    RenderBlockListWindow();
}
