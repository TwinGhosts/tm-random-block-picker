bool CharacterIsUpper(uint8 character)
{
    return character >= 0x41 && character <= 0x5A;
}

bool CharacterIsLower(uint8 character)
{
    return character >= 0x61 && character <= 0x7A;
}

bool CharacterIsDigit(uint8 character)
{
    return character >= 0x30 && character <= 0x39;
}
