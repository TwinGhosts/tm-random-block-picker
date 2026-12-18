// Extra filters beyond default/decoration/custom. Shape and surface are
// matched on the block's name, since official block names follow a fixed
// pattern like "RoadDirtCurve2" or "PlatformIceSlope2Base".

[Setting category="Filters" name="Skip effect blocks"]
bool S_SkipEffects = false;

[Setting category="Filters" name="Skip checkpoints"]
bool S_SkipCheckpoints = false;

[Setting category="Filters" name="Skip start and finish"]
bool S_SkipStartFinish = false;

[Setting category="Filters" name="Skip penalty blocks"]
bool S_SkipPenalty = false;

[Setting category="Filters" name="Chain blocks"]
bool S_ChainBlocks = false;

// Shapes and surfaces: when none are ticked, everything is allowed.
class NameTag
{
    string Label;
    string Keyword;
    bool Enabled = false;

    NameTag() {}
    NameTag(const string &in label, const string &in keyword)
    {
        Label = label;
        Keyword = keyword;
    }

    bool Matches(const string &in name) const
    {
        return name.Contains(Keyword);
    }
}

array<NameTag@> g_ShapeTags = {
    NameTag("Road", "Road"),
    NameTag("Platform", "Platform"),
    NameTag("Open zone", "Open"),
    NameTag("Track wall", "TrackWall"),
    NameTag("Deco wall", "DecoWall"),
    NameTag("Water", "Water")
};

array<NameTag@> g_SurfaceTags = {
    NameTag("Tech", "Tech"),
    NameTag("Dirt", "Dirt"),
    NameTag("Ice", "Ice"),
    NameTag("Grass", "Grass"),
    NameTag("Plastic", "Plastic"),
    NameTag("Sausage", "Bump")
};

// True when no tag is ticked, or the name matches one of the ticked tags.
bool MatchesTags(array<NameTag@>@ tags, const string &in name)
{
    bool anyEnabled = false;
    for (uint i = 0; i < tags.Length; i++) {
        if (!tags[i].Enabled) {
            continue;
        }
        anyEnabled = true;
        if (tags[i].Matches(name)) {
            return true;
        }
    }
    return !anyEnabled;
}

bool IsEffectBlock(CGameCtnBlockInfo@ info, const string &in name)
{
    return info.CharPhySpecialProperty !is null || name.Contains("Special");
}

bool PassesExtraFilters(CGameCtnBlockInfo@ info, const string &in name)
{
    auto waypoint = info.WaypointType;
    if (S_SkipCheckpoints && (waypoint == CGameCtnBlockInfo::EWayPointType::Checkpoint || name.Contains("Checkpoint"))) {
        return false;
    }
    if (S_SkipStartFinish && (waypoint == CGameCtnBlockInfo::EWayPointType::Start
            || waypoint == CGameCtnBlockInfo::EWayPointType::Finish
            || waypoint == CGameCtnBlockInfo::EWayPointType::StartFinish)) {
        return false;
    }
    if (S_SkipEffects && IsEffectBlock(info, name)) {
        return false;
    }
    if (S_SkipPenalty && name.Contains("Penalty")) {
        return false;
    }
    return MatchesTags(g_ShapeTags, name) && MatchesTags(g_SurfaceTags, name);
}

// The shape and surface a block's name says it has, like "Road" + "Dirt".
// Used to chain blocks: two blocks fit when both parts match.
string GetConnectionKey(const string &in name)
{
    string shape = "";
    for (uint i = 0; i < g_ShapeTags.Length; i++) {
        if (g_ShapeTags[i].Matches(name)) {
            shape = g_ShapeTags[i].Label;
            break;
        }
    }
    string surface = "";
    for (uint i = 0; i < g_SurfaceTags.Length; i++) {
        if (g_SurfaceTags[i].Matches(name)) {
            surface = g_SurfaceTags[i].Label;
            break;
        }
    }
    if (shape.Length == 0 && surface.Length == 0) {
        return "";
    }
    return shape + "/" + surface;
}

void RenderTagCheckboxes(array<NameTag@>@ tags)
{
    for (uint i = 0; i < tags.Length; i++) {
        if (i > 0) {
            UI::SameLine();
        }
        tags[i].Enabled = UI::Checkbox(tags[i].Label + "##" + tags[i].Keyword, tags[i].Enabled);
    }
}

void RenderExtraFilters()
{
    if (!UI::CollapsingHeader("More filters")) {
        return;
    }

    S_SkipEffects = UI::Checkbox("No effect blocks", S_SkipEffects);
    UI::SameLine();
    S_SkipCheckpoints = UI::Checkbox("No checkpoints", S_SkipCheckpoints);
    UI::SameLine();
    S_SkipStartFinish = UI::Checkbox("No start/finish", S_SkipStartFinish);
    UI::SameLine();
    S_SkipPenalty = UI::Checkbox("No penalty", S_SkipPenalty);

    UI::TextDisabled("Shape (none ticked = all)");
    RenderTagCheckboxes(g_ShapeTags);
    UI::TextDisabled("Surface (none ticked = all)");
    RenderTagCheckboxes(g_SurfaceTags);

    S_ChainBlocks = UI::Checkbox("Chain: each block matches the previous one's shape and surface", S_ChainBlocks);
}
