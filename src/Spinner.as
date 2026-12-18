// A ring of dots that spin, drawn at the cursor and taking up `size` pixels.
void Spinner(float size)
{
    vec2 pos = UI::GetCursorScreenPos();
    vec2 center = pos + vec2(size, size) / 2.0f;
    float radius = size * 0.35f;
    float dotRadius = Math::Max(1.5f, size * 0.06f);

    const int dots = 8;
    // One full turn every 0.8 seconds, moving one dot at a time.
    int head = int((Time::Now / 100) % uint64(dots));

    auto drawList = UI::GetWindowDrawList();
    for (int i = 0; i < dots; i++) {
        float angle = Math::PI2 * float(i) / float(dots) - Math::PI / 2.0f;
        vec2 dot = center + vec2(Math::Cos(angle), Math::Sin(angle)) * radius;
        // The head dot is brightest and the ones behind it fade out.
        int behind = (head - i + dots) % dots;
        float alpha = 1.0f - float(behind) / float(dots);
        drawList.AddCircleFilled(dot, dotRadius, vec4(0.85f, 0.90f, 1.0f, alpha));
    }

    UI::Dummy(vec2(size, size));
}
