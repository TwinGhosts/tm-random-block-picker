[Setting hidden]
bool S_ShowWindow = true;

void Main()
{
    print("Hello world from Random Block Picker!");
}

void RenderMenu()
{
    if (UI::MenuItem("Random Block Picker", "", S_ShowWindow)) {
        S_ShowWindow = !S_ShowWindow;
    }
}

void RenderInterface()
{
    if (!S_ShowWindow) {
        return;
    }

    if (UI::Begin("Random Block Picker", S_ShowWindow, UI::WindowFlags::AlwaysAutoResize)) {
        UI::Text("Hello world!");
    }
    UI::End();
}
