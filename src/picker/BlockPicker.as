uint64 pickFrameStart = 0;

void PickRandomBlocks(int count)
{
    BlockEntry@ emptySlot = null;
    array<BlockEntry@> slots;
    array<string> takenNames;

    pickerError = "";
    cancelRollRequested = false;

    for (uint i = 0; i < pickedBlocks.Length; i++)
    {
        if (pickedBlocks[i].pinned)
        {
            while (slots.Length < i)
            {
                slots.InsertLast(emptySlot);
            }
            slots.InsertLast(pickedBlocks[i]);
            takenNames.InsertLast(pickedBlocks[i].articleName);
        }
    }
    while (int(slots.Length) < count)
    {
        slots.InsertLast(emptySlot);
    }

    if (GetPluginMap() is null)
    {
        pickedBlocks.RemoveRange(0, pickedBlocks.Length);
        pickerError = "Open the map editor to pick blocks.";
        return;
    }

    ScanInventoryAsync();
    if (cancelRollRequested)
    {
        return;
    }
    if (!inventoryScanned)
    {
        pickedBlocks.RemoveRange(0, pickedBlocks.Length);
        pickerError = "Open the map editor to pick blocks.";
        return;
    }

    SeedForRoll();
    pickFrameStart = Time::Now;
    for (int pass = 0; pass < 2; pass++)
    {
        bool strict = pass == 0;
        array<dictionary@> triedIndices;
        for (int k = 0; k < blockKindCount; k++)
        {
            triedIndices.InsertLast(dictionary());
        }
        for (uint slotIndex = 0; slotIndex < slots.Length; slotIndex++)
        {
            if (slots[slotIndex] !is null)
            {
                continue;
            }
            @slots[slotIndex] = TakeFromRandomKind(triedIndices, takenNames, strict);
            if (cancelRollRequested)
            {
                return;
            }
        }
    }

    pickedBlocks.RemoveRange(0, pickedBlocks.Length);
    for (uint slotIndex = 0; slotIndex < slots.Length; slotIndex++)
    {
        if (slots[slotIndex] !is null)
        {
            pickedBlocks.InsertLast(slots[slotIndex]);
        }
    }

    if (pickedBlocks.Length == 0)
    {
        pickerError = "No blocks match the selected filters.";
        return;
    }

    RememberRoll();
    ChallengeOnRolled();
    ResetSelection();
    startnew(LoadPreviewsAsync);
}

bool PickYield()
{
    if (Time::Now - pickFrameStart > 8)
    {
        yield();
        pickFrameStart = Time::Now;
    }
    return cancelRollRequested;
}
