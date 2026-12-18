bool challengeWaiting = false;
string challengeTarget = "";
int challengeBaseline = 0;

bool IsChallengeLocked()
{
    return challengeMode && challengeWaiting;
}

void ChallengeOnRolled()
{
    challengeTarget = "";
    challengeWaiting = challengeMode && pickedBlocks.Length > 0;
}

void ChallengeOnSelected(BlockEntry@ block)
{
    if (!IsChallengeLocked() || block is null)
    {
        return;
    }
    challengeTarget = block.modelName;
    challengeBaseline = CountPlacedModels(challengeTarget);
}

void ChallengeTick()
{
    if (!IsChallengeLocked() || challengeTarget.Length == 0)
    {
        return;
    }
    if (CountPlacedModels(challengeTarget) > challengeBaseline)
    {
        challengePlacedCount++;
        challengeWaiting = false;
        challengeTarget = "";
    }
}

void ChallengeReset()
{
    challengeWaiting = false;
    challengeTarget = "";
}
