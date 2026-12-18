// Turns a block name like "TrackWallDiagRightStartCurve2Out" or
// "2-1-3-4-Ice-Light" into "Track Wall Diag Right Start Curve2 Out" and
// "2 1 3 4 Ice Light".
string PrettyBlockName(const string &in raw)
{
    string name = Text::StripFormatCodes(raw);
    string result = "";
    bool lastWasSpace = true;

    for (int i = 0; i < int(name.Length); i++) {
        uint8 c = name[i];

        if (c == 0x2D || c == 0x5F || c == 0x20) { // '-', '_', ' '
            if (!lastWasSpace) {
                result += " ";
                lastWasSpace = true;
            }
            continue;
        }

        if (CharIsUpper(c) && !lastWasSpace && i > 0) {
            uint8 prev = name[i - 1];
            bool nextIsLower = i + 1 < int(name.Length) && CharIsLower(name[i + 1]);
            // Split "TrackWall" and "Curve2Out", and the end of a run of
            // capitals like "ABCDef", but keep "ABC" together.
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

// Joins strings with a separator. Openplanet has no built-in join.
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