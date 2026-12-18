// Remembers the blocks of the last few rolls, so they don't come back
// right away.

[Setting category="General" name="No repeats for this many rolls" min=0 max=10 description="0 turns it off. Repeats are still used when there aren't enough other blocks."]
int S_NoRepeatRolls = 3;

array<array<string>> g_RollHistory;

void RememberRoll()
{
    array<string> names;
    for (uint i = 0; i < g_Blocks.Length; i++) {
        names.InsertLast(g_Blocks[i].ArticleName);
    }
    g_RollHistory.InsertLast(names);
    while (g_RollHistory.Length > 10) {
        g_RollHistory.RemoveAt(0);
    }
}

bool WasRolledRecently(const string &in articleName)
{
    if (S_NoRepeatRolls <= 0) {
        return false;
    }
    int first = Math::Max(0, int(g_RollHistory.Length) - S_NoRepeatRolls);
    for (int i = int(g_RollHistory.Length) - 1; i >= first; i--) {
        if (g_RollHistory[i].Find(articleName) >= 0) {
            return true;
        }
    }
    return false;
}

void ClearRollHistory()
{
    g_RollHistory.RemoveRange(0, g_RollHistory.Length);
}
