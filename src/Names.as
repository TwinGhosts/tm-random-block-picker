string PrettyBlockName(const string &in raw)
{
    string name = Text::StripFormatCodes(raw);
    string result = "";
    bool lastWasSpace = true;

    for (int i = 0; i < int(name.Length); i++) {
        uint8 c = name[i];

        if (c == 0x2D || c == 0x5F || c == 0x20) {
            if (!lastWasSpace) {
                result += " ";
                lastWasSpace = true;
            }
            continue;
        }

        if (CharIsUpper(c) && !lastWasSpace && i > 0) {
            uint8 prev = name[i - 1];
            bool nextIsLower = i + 1 < int(name.Length) && CharIsLower(name[i + 1]);
            if (CharIsLower(prev) || CharIsDigit(prev) || (CharIsUpper(prev) && nextIsLower)) {
                result += " ";
            }
        }

        result += name.SubStr(i, 1);
        lastWasSpace = false;
    }

    return result.Trim();
}

bool CharIsUpper(uint8 c) { return c >= 0x41 && c <= 0x5A; }
bool CharIsLower(uint8 c) { return c >= 0x61 && c <= 0x7A; }
bool CharIsDigit(uint8 c) { return c >= 0x30 && c <= 0x39; }

string JoinStrings(const array<string> &in parts, const string &in separator)
{
    string result = "";
    for (uint i = 0; i < parts.Length; i++) {
        if (i > 0) {
            result += separator;
        }
        result += parts[i];
    }
    return result;
}