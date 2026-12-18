string PrettyBlockName(const string &in rawName)
{
    string cleanName = Text::StripFormatCodes(rawName);
    string result = "";
    bool lastWasSpace = true;

    for (int i = 0; i < int(cleanName.Length); i++)
    {
        uint8 character = cleanName[i];

        if (character == 0x2D || character == 0x5F || character == 0x20)
        {
            if (!lastWasSpace)
            {
                result += " ";
                lastWasSpace = true;
            }
            continue;
        }

        if (CharacterIsUpper(character) && !lastWasSpace && i > 0)
        {
            uint8 previousCharacter = cleanName[i - 1];
            bool nextIsLower = i + 1 < int(cleanName.Length) && CharacterIsLower(cleanName[i + 1]);
            if (CharacterIsLower(previousCharacter) || CharacterIsDigit(previousCharacter) || (CharacterIsUpper(previousCharacter) && nextIsLower))
            {
                result += " ";
            }
        }

        result += cleanName.SubStr(i, 1);
        lastWasSpace = false;
    }

    return result.Trim();
}
