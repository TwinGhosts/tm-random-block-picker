CGameEditorPluginMapMapType@ GetPluginMap()
{
    auto editor = cast<CGameCtnEditorFree>(GetApp().Editor);
    if (editor is null)
    {
        return null;
    }
    return editor.PluginMapType;
}
