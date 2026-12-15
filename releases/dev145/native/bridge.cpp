#include <jni.h>
#include "llama.h"
#include <mutex>
#include <vector>
#include <string>
#include <memory>
#include <algorithm>
#include <thread>
#include <fstream>
#include <sstream>
static int choose_threads(){
 std::ifstream f("/proc/meminfo"); std::string key; long kb; std::string unit;
 std::string line; while(std::getline(f,line)){std::istringstream row(line); if(row>>key>>kb>>unit && key=="MemAvailable:")return kb>=786432 && std::thread::hardware_concurrency()>=2 ? 2 : 1;}
 return 1;
}
static std::mutex lock;
extern "C" JNIEXPORT jint JNICALL Java_org_evoxtv_app_NativeAi_probe(JNIEnv*,jclass){return 145;}
extern "C" JNIEXPORT jbyteArray JNICALL Java_org_evoxtv_app_NativeAi_infer(JNIEnv* e,jclass,jstring path,jstring prompt){
 std::lock_guard<std::mutex> guard(lock);
 if(!path||!prompt)return nullptr;
 const char* p=e->GetStringUTFChars(path,nullptr); if(!p)return nullptr;
 std::string file(p); e->ReleaseStringUTFChars(path,p);
 p=e->GetStringUTFChars(prompt,nullptr); if(!p)return nullptr;
 std::string input(p); e->ReleaseStringUTFChars(prompt,p);
 if(input.empty()||input.size()>2048)return nullptr;
 static std::once_flag backend;
 std::call_once(backend, []{llama_backend_init();});
 auto mp=llama_model_default_params(); mp.n_gpu_layers=0;
 std::unique_ptr<llama_model,decltype(&llama_model_free)> model(llama_model_load_from_file(file.c_str(),mp),llama_model_free);
 auto* m=model.get();
 if(!m)return nullptr;
 auto cp=llama_context_default_params(); const int threads=choose_threads(); cp.n_ctx=threads==1?256:512; cp.n_batch=128; cp.n_threads=threads; cp.n_threads_batch=threads;
 std::unique_ptr<llama_context,decltype(&llama_free)> context(llama_init_from_model(m,cp),llama_free);
 auto* c=context.get(); std::string out;
 if(c){
 auto* v=llama_model_get_vocab(m); std::vector<llama_token> t(128);
 int n=llama_tokenize(v,input.data(),input.size(),t.data(),t.size(),true,false);
 if(n>0&&n<=static_cast<int>(t.size())){
 bool decoded=llama_decode(c,llama_batch_get_one(t.data(),n))==0;
 std::unique_ptr<llama_sampler,decltype(&llama_sampler_free)> sampler(decoded?llama_sampler_init_greedy():nullptr,llama_sampler_free);
 auto* s=sampler.get();
 if(s){for(int i=0;i<32;i++){auto id=llama_sampler_sample(s,c,-1);if(llama_vocab_is_eog(v,id))break;char b[256];int k=llama_token_to_piece(v,id,b,sizeof(b),0,false);if(k>0)out.append(b,k);if(llama_decode(c,llama_batch_get_one(&id,1)))break;}}
 } }

 if(out.empty())return nullptr;
 auto a=e->NewByteArray(out.size());if(a)e->SetByteArrayRegion(a,0,out.size(),reinterpret_cast<const jbyte*>(out.data()));return a;
}
