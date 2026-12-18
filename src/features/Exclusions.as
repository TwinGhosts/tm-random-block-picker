array<string> excludedBlocks;
bool excludedLoaded = false;

void EnsureExcludedLoaded()
{
    if (excludedLoaded)
    {
        return;
    }
    excludedLoaded = true;
    excludedBlocks.RemoveRange(0, excludedBlocks.Length);
    auto savedNames = savedExcludedBlocks.Split("|");
    for (uint i = 0; i < savedNames.Length; i++)
    {
        if (savedNames[i].Length > 0)
        {
            excludedBlocks.InsertLast(savedNames[i]);
        }
    }
}

void SaveExcluded()
{
    savedExcludedBlocks = JoinStrings(excludedBlocks, "|");
}

bool IsExcluded(const string &in articleName)
{
    EnsureExcludedLoaded();
    return excludedBlocks.Find(articleName) >= 0;
}

void ExcludeBlock(const string &in articleName)
{
    EnsureExcludedLoaded();
    if (excludedBlocks.Find(articleName) < 0)
    {
        excludedBlocks.InsertLast(articleName);
        SaveExcluded();
    }
}

void UnexcludeBlock(const string &in articleName)
{
    EnsureExcludedLoaded();
    int index = excludedBlocks.Find(articleName);
    if (index >= 0)
    {
        excludedBlocks.RemoveAt(uint(index));
        SaveExcluded();
    }
}

void ClearExcluded()
{
    EnsureExcludedLoaded();
    excludedBlocks.RemoveRange(0, excludedBlocks.Length);
    SaveExcluded();
}

void ExcludeRow(int index)
{
    if (index < 0 || index >= int(pickedBlocks.Length))
    {
        return;
    }
    ExcludeBlock(pickedBlocks[index].articleName);
    pickedBlocks.RemoveAt(uint(index));

    if (selectedIndex == index)
    {
        selectedIndex = -1;
    }
    else if (selectedIndex > index)
    {
        selectedIndex--;
    }
    if (highlightedIndex >= int(pickedBlocks.Length))
    {
        highlightedIndex = int(pickedBlocks.Length) - 1;
    }
}
