array<array<string>> rollHistory;

void RememberRoll()
{
    array<string> articleNames;
    for (uint i = 0; i < pickedBlocks.Length; i++)
    {
        articleNames.InsertLast(pickedBlocks[i].articleName);
    }
    rollHistory.InsertLast(articleNames);
    while (rollHistory.Length > 10)
    {
        rollHistory.RemoveAt(0);
    }
}

bool WasRolledRecently(const string &in articleName)
{
    if (noRepeatRollCount <= 0)
    {
        return false;
    }
    int firstRoll = Math::Max(0, int(rollHistory.Length) - noRepeatRollCount);
    for (int i = int(rollHistory.Length) - 1; i >= firstRoll; i--)
    {
        if (rollHistory[i].Find(articleName) >= 0)
        {
            return true;
        }
    }
    return false;
}

void ClearRollHistory()
{
    rollHistory.RemoveRange(0, rollHistory.Length);
}
