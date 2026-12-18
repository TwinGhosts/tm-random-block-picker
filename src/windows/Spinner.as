const int spinnerDotCount = 8;

void Spinner(float size)
{
    vec2 position = UI::GetCursorScreenPos();
    vec2 center = position + vec2(size, size) / 2.0f;
    float radius = size * 0.35f;
    float dotRadius = Math::Max(1.5f, size * 0.06f);
    int headDot = int((Time::Now / 100) % uint64(spinnerDotCount));

    auto drawList = UI::GetWindowDrawList();
    for (int i = 0; i < spinnerDotCount; i++)
    {
        float angle = Math::PI2 * float(i) / float(spinnerDotCount) - Math::PI / 2.0f;
        vec2 dotPosition = center + vec2(Math::Cos(angle), Math::Sin(angle)) * radius;
        int dotsBehind = (headDot - i + spinnerDotCount) % spinnerDotCount;
        float alpha = 1.0f - float(dotsBehind) / float(spinnerDotCount);
        drawList.AddCircleFilled(dotPosition, dotRadius, vec4(0.85f, 0.90f, 1.0f, alpha));
    }

    UI::Dummy(vec2(size, size));
}
