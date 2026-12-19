#include "TianyiGameMode.h"

#include "TianyiWalker.h"

ATianyiGameMode::ATianyiGameMode()
{
    DefaultPawnClass = ATianyiWalker::StaticClass();
}
