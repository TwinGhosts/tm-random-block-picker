// Seeded random numbers, so the same seed gives the same roll for anyone
// with the same inventory and filters.

[Setting hidden]
bool S_UseSeed = false;

[Setting hidden]
string S_SeedText = "";

// Seed of the last roll, shown so it can be shared.
string g_LastSeed = "";

// Small xorshift generator. Not for security, just repeatable dice.
class Rng
{
    uint State = 1;

    void SetSeed(const string &in text)
    {
        // FNV-1a hash of the text, so words work as seeds too.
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

    // 0 up to but not including `max`.
    int NextInt(int max)
    {
        if (max <= 0) {
            return 0;
        }
        return int(Next() % uint(max));
    }
}

Rng g_Rng;

// Seeds g_Rng for a new roll, from the player's seed or a fresh one.
void SeedForRoll()
{
    if (S_UseSeed && S_SeedText.Length > 0) {
        g_LastSeed = S_SeedText;
    } else {
        g_LastSeed = tostring(Math::Rand(100000, 1000000));
    }
    g_Rng.SetSeed(g_LastSeed);
}

// A fixed seed should give the same roll every time, so history based
// rules that change between rolls are skipped.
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
