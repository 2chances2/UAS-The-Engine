#pragma once
namespace evoxtv {
struct Budget { int threads, context, batch; bool allowed; };
constexpr Budget budget(long available_kb, unsigned cores) {
 return available_kb < 393216 ? Budget{1,256,128,false} :
 (available_kb >= 786432 && cores >= 2 ? Budget{2,512,128,true} : Budget{1,256,128,true});
}
}
