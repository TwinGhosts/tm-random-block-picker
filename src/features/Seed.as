RandomGenerator randomGenerator;
string lastSeed = "";

void SeedForRoll()
{
    if (IsSeedFixed())
    {
        lastSeed = seedText;
    }
    else
    {
        lastSeed = tostring(Math::Rand(100000, 1000000));
    }
    randomGenerator.SetSeed(lastSeed);
}

bool IsSeedFixed()
{
    return useSeed && seedText.Length > 0;
}
