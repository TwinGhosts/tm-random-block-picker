string JoinStrings(const array<string> &in parts, const string &in separator)
{
    string result = "";
    for (uint i = 0; i < parts.Length; i++)
    {
        if (i > 0)
        {
            result += separator;
        }
        result += parts[i];
    }
    return result;
}
