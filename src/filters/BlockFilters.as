bool PassesNameFilters(const string &in blockName)
{
    if (skipCheckpoints && blockName.Contains("Checkpoint"))
    {
        return false;
    }
    if (skipEffectBlocks && IsEffectName(blockName))
    {
        return false;
    }
    if (skipPenaltyBlocks && blockName.Contains("Penalty"))
    {
        return false;
    }
    return MatchesTags(shapeTags, blockName) && MatchesTags(surfaceTags, blockName);
}

bool PassesBlockFilters(CGameCtnBlockInfo@ blockInfo, const string &in blockName)
{
    auto waypointType = blockInfo.WaypointType;
    if (skipCheckpoints && (waypointType == CGameCtnBlockInfo::EWayPointType::Checkpoint || blockName.Contains("Checkpoint")))
    {
        return false;
    }
    if (skipStartFinish && IsStartOrFinish(waypointType))
    {
        return false;
    }
    if (skipEffectBlocks && IsEffectBlock(blockInfo, blockName))
    {
        return false;
    }
    if (skipPenaltyBlocks && blockName.Contains("Penalty"))
    {
        return false;
    }
    return MatchesTags(shapeTags, blockName) && MatchesTags(surfaceTags, blockName);
}

bool IsStartOrFinish(CGameCtnBlockInfo::EWayPointType waypointType)
{
    return waypointType == CGameCtnBlockInfo::EWayPointType::Start
        || waypointType == CGameCtnBlockInfo::EWayPointType::Finish
        || waypointType == CGameCtnBlockInfo::EWayPointType::StartFinish;
}
