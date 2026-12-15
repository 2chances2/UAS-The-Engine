package org.evoxtv.app;
import android.app.Activity;
import android.os.Bundle;
import android.content.Intent;
import android.net.Uri;
import android.webkit.*;
import android.widget.Toast;
import java.io.*;
import java.util.*;
public final class MissionGraphActivity extends FullscreenActivity {
    WebView web;
    @Override public void onCreate(Bundle b){super.onCreate(b);web=new WebView(this);web.setBackgroundColor(0xff0a0e14);WebSettings s=web.getSettings();s.setJavaScriptEnabled(true);s.setAllowFileAccess(false);s.setAllowContentAccess(false);s.setDomStorageEnabled(false);s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);web.setWebViewClient(new WebViewClient(){
        @Override public WebResourceResponse shouldInterceptRequest(WebView v,WebResourceRequest request){Uri u=request.getUrl();String p=u.getPath();if("https".equals(u.getScheme())&&"appassets.androidplatform.net".equals(u.getHost())&&p!=null&&Arrays.asList("/assets/mission-control.html","/assets/vendor/three.module.js","/assets/vendor/three.core.js").contains(p)){try{return new WebResourceResponse(p.endsWith(".js")?"text/javascript":"text/html","UTF-8",getAssets().open(p.substring(8)));}catch(Exception ignored){}}return new WebResourceResponse("text/plain","UTF-8",403,"Blocked",Collections.emptyMap(),new ByteArrayInputStream(new byte[0]));}
        @Override public boolean shouldOverrideUrlLoading(WebView v,WebResourceRequest r){Uri u=r.getUrl();if("https".equals(u.getScheme())&&"github.com".equals(u.getHost()))try{startActivity(new Intent(Intent.ACTION_VIEW,u));}catch(Exception e){Toast.makeText(MissionGraphActivity.this,"Browser unavailable",Toast.LENGTH_SHORT).show();}return true;}
    });setContentView(web);web.loadUrl("https://appassets.androidplatform.net/assets/mission-control.html?tv=1"+(getIntent().getBooleanExtra("memory3d",false)?"&memory3d=1":""));}
    @Override protected void onDestroy(){if(web!=null){web.destroy();web=null;}super.onDestroy();}
}

