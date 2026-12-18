const int maximumTriesPerKind = 300;

BlockEntry@ TakeFromRandomKind(array<dictionary@>@ triedIndices, array<string>@ takenNames, bool strict)
{
    array<int> kinds;
    for (int k = 0; k < blockKindCount; k++)
    {
        if (IsKindEnabled(BlockKind(k)) && triedIndices[k].GetSize() < kindBuckets[k].Length)
        {
            kinds.InsertLast(k);
        }
    }
    while (kinds.Length > 0)
    {
        int pickIndex = randomGenerator.NextInt(int(kinds.Length));
        int k = kinds[pickIndex];
        auto block = TakeFromKind(BlockKind(k), triedIndices[k], takenNames, strict);
        if (block !is null || cancelRollRequested)
        {
            return block;
        }
        kinds.RemoveAt(uint(pickIndex));
    }
    return null;
}

BlockEntry@ TakeFromKind(BlockKind kind, dictionary@ triedIndices, array<string>@ takenNames, bool strict)
{
    auto bucket = kindBuckets[int(kind)];
    for (int attempt = 0; attempt < maximumTriesPerKind; attempt++)
    {
        if (triedIndices.GetSize() >= bucket.Length || PickYield())
        {
            return null;
        }
        uint index = uint(randomGenerator.NextInt(int(bucket.Length)));
        string key = tostring(index);
        if (triedIndices.Exists(key))
        {
            continue;
        }
        triedIndices.Set(key, true);
        auto block = TryArticle(bucket[index], kind, takenNames, strict);
        if (block !is null)
        {
            return block;
        }
    }
    return null;
}
