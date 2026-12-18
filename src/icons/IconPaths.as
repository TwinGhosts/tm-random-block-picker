string GetReadablePath(CSystemFidFile@ fidFile)
{
    string fullName = fidFile.FullFileName;
    string fileName = fidFile.FileName;

    if (fullName.EndsWith("_CustomBlock"))
    {
        return FindCustomBlockFile(fullName);
    }

    if (!fidFile.IsReadOnly && fullName != "<virtual>" && !fullName.StartsWith("<fake>") && IO::FileExists(fullName))
    {
        return fullName;
    }

    string extractedPath = GetExtractPath(fidFile);
    string pathOnDisk = FindExtractedCopy(extractedPath, fileName);
    if (pathOnDisk.Length == 0)
    {
        Fids::Extract(fidFile);
        pathOnDisk = FindExtractedCopy(extractedPath, fileName);
    }
    if (pathOnDisk.Length > 0)
    {
        return pathOnDisk;
    }

    string foundPath = FindExtractedFile(fileName);
    if (foundPath.Length == 0)
    {
        string folderName = fidFile.ParentFolder is null ? "none" : string(fidFile.ParentFolder.FullDirName);
        trace("Extracted " + fileName + " but could not find it at " + extractedPath + " (game folder: " + folderName + ")");
    }
    return foundPath;
}

string GetExtractPath(CSystemFidFile@ fidFile)
{
    string relativePath = fidFile.FileName;
    auto folder = fidFile.ParentFolder;
    while (folder !is null)
    {
        string folderName = folder.DirName;
        if (folderName.Length > 0)
        {
            relativePath = folderName + "/" + relativePath;
        }
        if (folderName.ToLower() == "gamedata")
        {
            return IO::FromDataFolder("Extract/" + relativePath);
        }
        @folder = folder.ParentFolder;
    }

    string normalizedPath = string(fidFile.FullFileName).Replace("\\", "/");
    int index = normalizedPath.IndexOf("GameData/");
    if (index < 0)
    {
        return "";
    }
    return IO::FromDataFolder("Extract/" + normalizedPath.SubStr(index));
}
