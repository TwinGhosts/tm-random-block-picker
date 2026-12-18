// Challenge mode: after a roll you have to select one of the results and
// place it in the map before you can roll again.

[Setting hidden]
bool S_ChallengeMode = false;

[Setting hidden]
int S_ChallengePlaced = 0;

bool g_ChallengeWaiting = false;
// Name of the selected block we wait for, and how many were in the map
// when it was selected.
string g_ChallengeTarget = "";
int g_ChallengeBaseline = 0;

bool IsChallengeLocked()
{
    return S_ChallengeMode && g_ChallengeWaiting;
}

int CountPlacedBlocks(const string &in infoName)
{
    auto editor = cast<CGameCtnEditorFree>(GetApp().Editor);
    if (editor is null || editor.Challenge is null) {
        return 0;
    }
    auto map = editor.Challenge;
    int count = 0;
    for (uint i = 0; i < map.Blocks.Length; i++) {
        auto info = map.Blocks[i].BlockInfo;
        if (info !is null && string(info.Name) == infoName) {
            count++;
        }
    }
    // Items placed in the map count too.
    for (uint i = 0; i < map.AnchoredObjects.Length; i++) {
        auto model = map.AnchoredObjects[i].ItemModel;
        if (model !is null && string(model.Name) == infoName) {
            count++;
        }
    }
    return count;
}

void ChallengeOnRolled()
{
    g_ChallengeTarget = "";
    g_ChallengeWaiting = S_ChallengeMode && g_Blocks.Length > 0;
}

void ChallengeOnSelected(BlockEntry@ block)
{
    if (!IsChallengeLocked() || block is null) {
        return;
    }
    g_ChallengeTarget = block.ModelName;
    g_ChallengeBaseline = CountPlacedBlocks(g_ChallengeTarget);
}

// Called a few times a second from Main to spot the placed block.
void ChallengeTick()
{
    if (!IsChallengeLocked() || g_ChallengeTarget.Length == 0) {
        return;
    }
    if (CountPlacedBlocks(g_ChallengeTarget) > g_ChallengeBaseline) {
        S_ChallengePlaced++;
        g_ChallengeWaiting = false;
        g_ChallengeTarget = "";
    }
}

void ChallengeReset()
{
    g_ChallengeWaiting = false;
    g_ChallengeTarget = "";
}

void RenderChallengeStatus()
{
    if (!S_ChallengeMode) {
        return;
    }
    UI::Text("\\$fd6Challenge\\$z  Placed: " + S_ChallengePlaced);
    UI::SameLine();
    if (!g_ChallengeWaiting) {
        UI::TextDisabled("Roll when you're ready.");
    } else if (g_ChallengeTarget.Length == 0) {
        UI::TextDisabled("Select a result, then place it to unlock Roll.");
    } else {
        UI::TextDisabled("Place " + PrettyBlockName(g_ChallengeTarget) + " to unlock Roll.");
    }
    if (g_ChallengeWaiting) {
        UI::SameLine();
        if (UI::Button("Skip")) {
            ChallengeReset();
        }
    }
    UI::SameLine();
    if (UI::Button("Reset count")) {
        S_ChallengePlaced = 0;
    }
}
