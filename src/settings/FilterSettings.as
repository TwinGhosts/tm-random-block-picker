[Setting category="Filters" name="Skip effect blocks"]
bool skipEffectBlocks = false;

[Setting category="Filters" name="Skip checkpoints"]
bool skipCheckpoints = false;

[Setting category="Filters" name="Skip start and finish"]
bool skipStartFinish = false;

[Setting category="Filters" name="Skip penalty blocks"]
bool skipPenaltyBlocks = false;

[Setting category="Filters" name="Effect block chance (%)" min=0 max=100 description="How often an effect block is kept when one comes up. 100 treats them like any other block."]
int effectBlockChance = 25;

[Setting hidden]
string savedShapeTags = "";

[Setting hidden]
string savedSurfaceTags = "";
