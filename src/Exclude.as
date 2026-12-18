// Blocks the player never wants to roll again, saved between sessions as
// inventory names separated by "|".

[Setting hidden]
string S_ExcludedBlocks = "";

array<string> g_Excluded;
bool g_ExcludedLoaded = false;

void EnsureExcludedLoaded()
{
    if (g_ExcludedLoaded) {
        return;
    }
    g_ExcludedLoaded = true;
    g_Excluded.RemoveRange(0, g_Excluded.Length);
    auto names = S_ExcludedBlocks.Split("|");
    for (uint i = 0; i < names.Length; i++) {
        if (names[i].Length > 0) {
            g_Excluded.InsertLast(names[i]);
        }
    }
}

void SaveExcluded()
{
    S_ExcludedBlocks = string::Join(g_Excluded, "|");
}

bool IsExcluded(const string &in articleName)
{
    EnsureExcludedLoaded();
    return g_Excluded.Find(articleName) >= 0;
}

void ExcludeBlock(const string &in articleName)
{
    EnsureExcludedLoaded();
    if (g_Excluded.Find(articleName) < 0) {
        g_Excluded.InsertLast(articleName);
        SaveExcluded();
    }
}

void UnexcludeBlock(const string &in articleName)
{
    EnsureExcludedLoaded();
    int ix = g_Excluded.Find(articleName);
    if (ix >= 0) {
        g_Excluded.RemoveAt(uint(ix));
        SaveExcluded();
    }
}

void ClearExcluded()
{
    EnsureExcludedLoaded();
    g_Excluded.RemoveRange(0, g_Excluded.Length);
    SaveExcluded();
}

// Removes a row from the current results and bans it from future rolls.
void ExcludeRow(int index)
{
    if (index < 0 || index >= int(g_Blocks.Length)) {
        return;
    }
    ExcludeBlock(g_Blocks[index].ArticleName);
    g_Blocks.RemoveAt(uint(index));

    if (g_Selected == index) {
        g_Selected = -1;
    } else if (g_Selected > index) {
        g_Selected--;
    }
    if (g_Highlighted >= int(g_Blocks.Length)) {
        g_Highlighted = int(g_Blocks.Length) - 1;
    }
}

// List of excluded blocks with a button to bring each one back.
void RenderExcludedList()
{
    EnsureExcludedLoaded();
    if (!UI::TreeNode("Excluded blocks (" + g_Excluded.Length + ")###excluded")) {
        return;
    }
    if (g_Excluded.Length == 0) {
        UI::TextDisabled("Right click a result to exclude it.");
    } else {
        if (UI::Button("Clear all")) {
            ClearExcluded();
        }
        // Iterate on a copy, since a click removes an entry.
        array<string> names = g_Excluded;
        for (uint i = 0; i < names.Length; i++) {
            UI::PushID("ex" + i);
            if (UI::Button(Icons::Times)) {
                UnexcludeBlock(names[i]);
            }
            UI::SameLine();
            UI::Text(PrettyBlockName(names[i]));
            UI::PopID();
        }
    }
    UI::TreePop();
}

// Right click menu for a result row.
int g_ContextRow = -1;
bool g_ContextMenuPending = false;
// True while the menu is open, so clicks in it don't also hit the rows.
bool g_ContextMenuOpen = false;

// Called from inside the table, where the ID stack differs, so the popup is
// opened later from RenderRowContextMenu.
void OpenRowContextMenu(int index)
{
    g_ContextRow = index;
    g_ContextMenuPending = true;
}

void RenderRowContextMenu()
{
    if (g_ContextMenuPending) {
        g_ContextMenuPending = false;
        UI::OpenPopup("BlockRowMenu");
    }
    g_ContextMenuOpen = UI::BeginPopup("BlockRowMenu");
    if (!g_ContextMenuOpen) {
        return;
    }
    if (g_ContextRow >= 0 && g_ContextRow < int(g_Blocks.Length)) {
        auto block = g_Blocks[g_ContextRow];
        UI::TextDisabled(block.Name);
        UI::Separator();
        if (UI::MenuItem("Select")) {
            SelectBlock(g_ContextRow);
        }
        if (UI::MenuItem(block.Pinned ? "Unpin" : "Pin")) {
            block.Pinned = !block.Pinned;
        }
        if (UI::MenuItem("Exclude from future rolls")) {
            ExcludeRow(g_ContextRow);
        }
    } else {
        UI::CloseCurrentPopup();
    }
    UI::EndPopup();
}
