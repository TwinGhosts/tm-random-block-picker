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

[Setting category="Filters" name="Effect block chance (%)" min=0 max=100 description="How often an effect block is kept when one comes up. 100 treats them like any other block."]
int S_EffectChance = 25;

const array<string> EFFECT_WORDS = {"Special", "Turbo", "Boost", "Reset", "NoEngine", "NoSteering", "SlowMotion", "Fragile", "Cruise", "NoBrake"};

// Effect blocks recognised by name, so we can weigh them before loading.
bool IsEffectName(const string &in name)
{
    for (uint i = 0; i < EFFECT_WORDS.Length; i++) {
        if (name.Contains(EFFECT_WORDS[i])) {
            return true;
        }
    }
    return false;
}

bool IsEffectBlock(CGameCtnBlockInfo@ info, const string &in name)
{
    return info.CharPhySpecialProperty !is null || IsEffectName(name);
}

// Filters that only need the name, used for items which have no block data.
bool PassesNameFilters(const string &in name)
{
    if (S_SkipCheckpoints && name.Contains("Checkpoint")) {
        return false;
    }
    if (S_SkipEffects && IsEffectName(name)) {
        return false;
    }
    if (S_SkipPenalty && name.Contains("Penalty")) {
        return false;
    }
    return MatchesTags(g_ShapeTags, name) && MatchesTags(g_SurfaceTags, name);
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

// Ticked shapes and surfaces are saved as a comma separated keyword list.
[Setting hidden]
string S_ShapeTagsSaved = "";

[Setting hidden]
string S_SurfaceTagsSaved = "";

string TagsToString(array<NameTag@>@ tags)
{
    array<string> enabled;
    for (uint i = 0; i < tags.Length; i++) {
        if (tags[i].Enabled) {
            enabled.InsertLast(tags[i].Keyword);
        }
    }
    return JoinStrings(enabled, ",");
}

void TagsFromString(array<NameTag@>@ tags, const string &in saved)
{
    auto keywords = saved.Split(",");
    for (uint i = 0; i < tags.Length; i++) {
        tags[i].Enabled = keywords.Find(tags[i].Keyword) >= 0;
    }
}

void LoadTagSettings()
{
    TagsFromString(g_ShapeTags, S_ShapeTagsSaved);
    TagsFromString(g_SurfaceTags, S_SurfaceTagsSaved);
}

void SaveTagSettings()
{
    S_ShapeTagsSaved = TagsToString(g_ShapeTags);
    S_SurfaceTagsSaved = TagsToString(g_SurfaceTags);
}

void RenderTagCheckboxes(array<NameTag@>@ tags)
{
    bool changed = false;
    for (uint i = 0; i < tags.Length; i++) {
        if (i > 0) {
            UI::SameLine();
        }
        bool enabled = UI::Checkbox(tags[i].Label + "##" + tags[i].Keyword, tags[i].Enabled);
        if (enabled != tags[i].Enabled) {
            tags[i].Enabled = enabled;
            changed = true;
        }
    }
    if (changed) {
        SaveTagSettings();
    }
}

// Filters tab: what kinds of blocks may come up.
void RenderFiltersTab()
{
    UI::TextDisabled("Skip");
    S_SkipEffects = UI::Checkbox("Effect blocks", S_SkipEffects);
    UI::SameLine();
    S_SkipCheckpoints = UI::Checkbox("Checkpoints", S_SkipCheckpoints);
    UI::SameLine();
    S_SkipStartFinish = UI::Checkbox("Start/finish", S_SkipStartFinish);
    UI::SameLine();
    S_SkipPenalty = UI::Checkbox("Penalty", S_SkipPenalty);

    UI::Separator();
    UI::TextDisabled("Shape (none ticked = all)");
    RenderTagCheckboxes(g_ShapeTags);
    UI::TextDisabled("Surface (none ticked = all)");
    RenderTagCheckboxes(g_SurfaceTags);
}

// Roll options tab: how rolling behaves.
void RenderRollOptionsTab()
{
    UI::SetNextItemWidth(140);
    S_EffectChance = UI::SliderInt("Effect block chance (%)", S_EffectChance, 0, 100);

    UI::SetNextItemWidth(140);
    S_NoRepeatRolls = UI::SliderInt("No repeats for this many rolls", S_NoRepeatRolls, 0, 10);

    UI::Separator();
    UI::TextDisabled("Seed");
    RenderSeedControls();

    UI::Separator();
    UI::TextDisabled("Challenge");
    bool challenge = UI::Checkbox("Place the selected block before rolling again", S_ChallengeMode);
    if (challenge != S_ChallengeMode) {
        S_ChallengeMode = challenge;
        ChallengeReset();
    }
}