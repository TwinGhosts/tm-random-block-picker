void RenderBlockListWindow()
{
    if (!S_ShowWindow) {
        return;
    }

    UI::SetNextWindowSize(480, 420, UI::Cond::FirstUseEver);
    if (UI::Begin("Random Block Picker", S_ShowWindow)) {
        RenderControls();

        if (g_PickerError.Length > 0) {
            UI::TextDisabled(g_PickerError);
        } else if (g_Blocks.Length == 0) {
            UI::TextDisabled("No blocks picked yet.");
        } else {
            RenderBlockTable();
        }
    }
    UI::End();
}

// Roll button, result count and the block type filters.
void RenderControls()
{
    if (UI::Button("Roll")) {
        PickRandomBlocks(S_BlockCount);
    }

    UI::SameLine();
    UI::SetNextItemWidth(100);
    S_BlockCount = Math::Clamp(UI::InputInt("Results", S_BlockCount), 1, 25);

    S_IncludeDefault = UI::Checkbox("Default Blocks", S_IncludeDefault);
    UI::SameLine();
    S_IncludeDecoration = UI::Checkbox("Decorations", S_IncludeDecoration);
    UI::SameLine();
    S_IncludeCustom = UI::Checkbox("Custom Blocks", S_IncludeCustom);

    UI::Separator();
}

void RenderBlockTable()
{
    int flags = UI::TableFlags::RowBg | UI::TableFlags::BordersInnerH | UI::TableFlags::ScrollY;
    if (!UI::BeginTable("blocks", 2, flags)) {
        return;
    }

    UI::TableSetupColumn("Preview", UI::TableColumnFlags::WidthFixed, float(S_PreviewSize + 8));
    UI::TableSetupColumn("Block", UI::TableColumnFlags::WidthStretch);

    for (uint i = 0; i < g_Blocks.Length; i++) {
        auto block = g_Blocks[i];
        UI::PushID(int(i));
        UI::TableNextRow();

        UI::TableNextColumn();
        RenderPreview(block);

        UI::TableNextColumn();
        UI::Text(block.Name);
        if (block.PageName.Length > 0) {
            UI::TextDisabled(block.PageName);
        }
        UI::Text(BlockKindLabel(block.Kind));

        UI::PopID();
    }

    UI::EndTable();
}

void RenderPreview(BlockEntry@ block)
{
    vec2 size = vec2(float(S_PreviewSize), float(S_PreviewSize));
    if (block.Preview !is null) {
        UI::Image(block.Preview, size);
        return;
    }

    // Placeholder while the icon loads, or when the block has none.
    UI::BeginDisabled();
    UI::Button(block.IconLoaded ? block.Initials : "...", size);
    UI::EndDisabled();
}
