#include "resource_budget.h"
using evoxtv::budget;
static_assert(!budget(0,4).allowed);
static_assert(!budget(393215,4).allowed);
static_assert(budget(393216,4).allowed);
static_assert(budget(786431,4).threads==1);
static_assert(budget(786432,1).threads==1);
static_assert(budget(786432,2).threads==2);
static_assert(budget(786432,2).context==512);
static_assert(budget(393216,2).context==256);
int main(){}
