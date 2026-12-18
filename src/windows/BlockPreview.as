void RenderBlockPreview(BlockEntry@ block)
{
    vec2 size = vec2(float(previewSize), float(previewSize));
    if (block.preview !is null)
    {
        UI::Image(block.preview, size, vec2(0, 1), vec2(1, 0));
        return;
    }

    if (!block.iconLoaded)
    {
        Spinner(size.x);
        return;
    }
    UI::BeginDisabled();
    UI::Button(block.initials, size);
    UI::EndDisabled();
}
