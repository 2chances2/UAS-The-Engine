#include <jni.h>
#include "llama.h"
#include <mutex>
#include <vector>
#include <string>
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
 llama_backend_init();
 auto mp=llama_model_default_params(); mp.n_gpu_layers=0;
 auto* m=llama_model_load_from_file(file.c_str(),mp);
 if(!m)return nullptr;
 auto cp=llama_context_default_params(); cp.n_ctx=512; cp.n_batch=256; cp.n_threads=2; cp.n_threads_batch=2;
 auto* c=llama_init_from_model(m,cp); std::string out;
 if(c){
 auto* v=llama_model_get_vocab(m); std::vector<llama_token> t(256);
 int n=llama_tokenize(v,input.data(),input.size(),t.data(),t.size(),true,false);
 if(n>0&&n<=256&&llama_decode(c,llama_batch_get_one(t.data(),n))==0){
 auto* s=llama_sampler_init_greedy();
 if(s){for(int i=0;i<32;i++){auto id=llama_sampler_sample(s,c,-1);if(llama_vocab_is_eog(v,id))break;char b[256];int k=llama_token_to_piece(v,id,b,sizeof(b),0,false);if(k>0)out.append(b,k);if(llama_decode(c,llama_batch_get_one(&id,1)))break;}llama_sampler_free(s);}
 } llama_free(c);}
 llama_model_free(m);
 if(out.empty())return nullptr;
 auto a=e->NewByteArray(out.size());if(a)e->SetByteArrayRegion(a,0,out.size(),reinterpret_cast<const jbyte*>(out.data()));return a;
}
