class RandomGenerator
{
    uint state = 1;

    void SetSeed(const string &in seed)
    {
        uint hash = 2166136261;
        for (int i = 0; i < int(seed.Length); i++)
        {
            hash ^= uint(seed[i]);
            hash *= 16777619;
        }
        state = hash == 0 ? 1 : hash;
    }

    uint Next()
    {
        uint x = state;
        x ^= x << 13;
        x ^= x >> 17;
        x ^= x << 5;
        state = x;
        return x;
    }

    int NextInt(int maximum)
    {
        if (maximum <= 0)
        {
            return 0;
        }
        return int(Next() % uint(maximum));
    }
}
