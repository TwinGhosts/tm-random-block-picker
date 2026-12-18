[Setting hidden]
bool showWindow = true;

[Setting category="General" name="Number of blocks" min=1 max=25]
int resultCount = 5;

[Setting category="General" name="Preview size" min=32 max=128]
int previewSize = 64;

[Setting category="General" name="Controller navigation" description="D-pad moves the highlight and A selects while the window has focus."]
bool controllerNavigation = true;

[Setting category="General" name="No repeats for this many rolls" min=0 max=10 description="0 turns it off. Repeats are still used when there aren't enough other blocks."]
int noRepeatRollCount = 3;
