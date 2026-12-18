string FindExtractedCopy(const string &in expectedPath, const string &in fileName)
{
    if (expectedPath.Length == 0)
    {
        return "";
    }
    array<string> candidates =
    {
        expectedPath,
        expectedPath + fileName,
        expectedPath + "/" + fileName
    };
    for (uint i = 0; i < candidates.Length; i++)
    {
        if (IO::FileExists(candidates[i]))
        {
            return candidates[i];
        }
    }
    return "";
}

string FindExtractedFile(const string &in fileName)
{
    string rootFolder = IO::FromDataFolder("Extract");
    if (!IO::FolderExists(rootFolder))
    {
        return "";
    }
    auto files = IO::IndexFolder(rootFolder, true);
    string forwardSuffix = "/" + fileName.ToLower();
    string backwardSuffix = "\\" + fileName.ToLower();
    for (uint i = 0; i < files.Length; i++)
    {
        string lowerPath = files[i].ToLower();
        if (lowerPath.EndsWith(forwardSuffix) || lowerPath.EndsWith(backwardSuffix))
        {
            return files[i];
        }
    }
    return "";
}
