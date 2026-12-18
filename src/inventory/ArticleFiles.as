bool ArticleFileEndsWith(CGameCtnArticle@ article, const string &in suffix)
{
    auto fidFile = article.CollectorFid;
    if (fidFile is null)
    {
        return false;
    }
    return string(fidFile.FileName).ToLower().EndsWith(suffix);
}

bool IsItemArticle(CGameCtnArticle@ article)
{
    return ArticleFileEndsWith(article, ".item.gbx");
}

bool IsMacroblockArticle(CGameCtnArticle@ article)
{
    return ArticleFileEndsWith(article, ".macroblock.gbx");
}
