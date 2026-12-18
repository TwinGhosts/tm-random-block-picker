array<BlockEntry@> pickedBlocks;
string pickerError;
bool isRolling = false;
bool cancelRollRequested = false;

bool CanRoll()
{
    return !isRolling && !IsChallengeLocked();
}

void RequestRoll()
{
    if (CanRoll())
    {
        startnew(RollAsync);
    }
}

void RollAsync()
{
    if (isRolling)
    {
        return;
    }
    isRolling = true;
    uint64 rollStart = Time::Now;
    yield();
    PickRandomBlocks(resultCount);
    while (!cancelRollRequested && Time::Now - rollStart < 300)
    {
        yield();
    }
    isRolling = false;
    cancelRollRequested = false;
}

void CancelRoll()
{
    if (isRolling)
    {
        cancelRollRequested = true;
    }
}
