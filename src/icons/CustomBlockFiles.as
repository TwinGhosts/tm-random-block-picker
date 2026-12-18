string FindCustomBlockFile(const string &in fullName)
{
    string path = fullName.Replace("/", "\\");
    path = path.SubStr(0, path.Length - 12);

    int index = path.IndexOf("UserDrive\\");
    if (index < 0)
    {
        return "";
    }
    string relativePath = path.SubStr(index + 10);
    if (relativePath.StartsWith("Stadium\\"))
    {
        relativePath = relativePath.SubStr(8);
    }

    array<string> candidates =
    {
        IO::FromUserGameFolder(relativePath),
        IO::FromUserGameFolder("Blocks\\" + relativePath),
        IO::FromUserGameFolder("Items\\" + relativePath)
    };
    for (uint i = 0; i < candidates.Length; i++)
    {
        if (IO::FileExists(candidates[i]))
        {
            return candidates[i];
        }
    }
    trace("Could not find custom block file for " + fullName);
    return "";
}
