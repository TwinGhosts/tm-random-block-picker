[Setting hidden]
bool S_UseSeed = false;

[Setting hidden]
string S_SeedText = "";

string g_LastSeed = "";

class Rng
{
    uint State = 1;

    void SetSeed(const string &in text)
    {
        uint hash = 2166136261;
        for (int i = 0; i < int(text.Length); i++) {
            hash ^= uint(text[i]);
            hash *= 16777619;
        }
        State = hash == 0 ? 1 : hash;
    }

    uint Next()
    {
        uint x = State;
        x ^= x << 13;
        x ^= x >> 17;
        x ^= x << 5;
        State = x;
        return x;
    }

    int NextInt(int max)
    {
        if (max <= 0) {
            return 0;
        }
        return int(Next() % uint(max));
    }
}

Rng g_Rng;

void SeedForRoll()
{
    if (S_UseSeed && S_SeedText.Length > 0) {
        g_LastSeed = S_SeedText;
    } else {
        g_LastSeed = tostring(Math::Rand(100000, 1000000));
    }
    g_Rng.SetSeed(g_LastSeed);
}

bool IsSeedFixed()
{
    return S_UseSeed && S_SeedText.Length > 0;
}

void RenderSeedControls()
{
    S_UseSeed = UI::Checkbox("Use seed", S_UseSeed);
    UI::SameLine();
    UI::SetNextItemWidth(140);
    S_SeedText = UI::InputText("##seed", S_SeedText);
    if (UI::IsItemHovered()) {
        UI::SetTooltip("Friends with the same seed, filters and blocks get the same roll.");
    }

    if (g_LastSeed.Length > 0) {
        UI::SameLine();
        UI::TextDisabled("Last seed: " + g_LastSeed);
        UI::SameLine();
        if (UI::Button(Icons::Clipboard + "##copyseed")) {
            IO::SetClipboard(g_LastSeed);
        }
        if (UI::IsItemHovered()) {
            UI::SetTooltip("Copy seed");
        }
    }
}
