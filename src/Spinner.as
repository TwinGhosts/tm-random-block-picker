void Spinner(float size)
{
    vec2 pos = UI::GetCursorScreenPos();
    vec2 center = pos + vec2(size, size) / 2.0f;
    float radius = size * 0.35f;
    float dotRadius = Math::Max(1.5f, size * 0.06f);

    const int dots = 8;
    int head = int((Time::Now / 100) % uint64(dots));

    auto drawList = UI::GetWindowDrawList();
    for (int i = 0; i < dots; i++) {
        float angle = Math::PI2 * float(i) / float(dots) - Math::PI / 2.0f;
        vec2 dot = center + vec2(Math::Cos(angle), Math::Sin(angle)) * radius;
        int behind = (head - i + dots) % dots;
        float alpha = 1.0f - float(behind) / float(dots);
        drawList.AddCircleFilled(dot, dotRadius, vec4(0.85f, 0.90f, 1.0f, alpha));
    }

    UI::Dummy(vec2(size, size));
}
