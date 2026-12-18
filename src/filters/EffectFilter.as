const array<string> effectWords =
{
    "Special",
    "Turbo",
    "Boost",
    "Reset",
    "NoEngine",
    "NoSteering",
    "SlowMotion",
    "Fragile",
    "Cruise",
    "NoBrake"
};

bool IsEffectName(const string &in blockName)
{
    for (uint i = 0; i < effectWords.Length; i++)
    {
        if (blockName.Contains(effectWords[i]))
        {
            return true;
        }
    }
    return false;
}

bool IsEffectBlock(CGameCtnBlockInfo@ blockInfo, const string &in blockName)
{
    return blockInfo.CharPhySpecialProperty !is null || IsEffectName(blockName);
}
