package org.evoxtv.app;
import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.os.Bundle;
import android.text.InputType;
import android.view.View;
import android.widget.*;
import org.json.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class MissionActivity extends FullscreenActivity {
    static volatile String session="";
    static final String BASE="http://127.0.0.1:8765";
    final ExecutorService worker=Executors.newSingleThreadExecutor();
    final int bg=0xff080b19,panel=0xff19233a,ink=0xfff4f6ff,muted=0xffaab8d1,accent=0xff45e3eb;
    TextView status,output,heading;
    EditText code; Button pair; LinearLayout actions;
    boolean busy=false;
    int dp(int v){return Math.round(v*getResources().getDisplayMetrics().density);}
    TextView text(String value,int size,int color,boolean bold){TextView t=new TextView(this);t.setText(value);t.setTextSize(size);t.setTextColor(color);if(bold)t.setTypeface(Typeface.DEFAULT,Typeface.BOLD);t.setPadding(0,dp(4),0,dp(4));return t;}
    GradientDrawable shape(int color,boolean focus){GradientDrawable g=new GradientDrawable();g.setColor(color);g.setCornerRadius(dp(8));g.setStroke(dp(focus?3:1),focus?accent:0xff273747);return g;}
    Button button(String title,Runnable click){Button x=new Button(this);x.setText(title);x.setAllCaps(false);x.setTextColor(ink);x.setTextSize(16);x.setMinHeight(dp(46));x.setGravity(android.view.Gravity.CENTER_VERTICAL|android.view.Gravity.START);x.setPadding(dp(12),dp(5),dp(12),dp(5));StateListDrawable s=new StateListDrawable();s.addState(new int[]{android.R.attr.state_focused},shape(0xff23434c,true));s.addState(new int[]{},shape(panel,false));x.setBackground(s);x.setOnClickListener(v->click.run());LinearLayout.LayoutParams p=new LinearLayout.LayoutParams(-1,-2);p.bottomMargin=dp(5);x.setLayoutParams(p);return x;}
    @Override public void onCreate(Bundle state){
        super.onCreate(state);
        LinearLayout root=new LinearLayout(this);root.setOrientation(LinearLayout.VERTICAL);root.setPadding(dp(14),dp(10),dp(14),dp(10));root.setBackgroundColor(bg);
        LinearLayout header=new LinearLayout(this);header.setOrientation(LinearLayout.HORIZONTAL);TextView title=text("EvoXTV  /  MISSION CONTROL",24,accent,true);header.addView(title,new LinearLayout.LayoutParams(0,-2,1));Button close=button("Back",()->finish());header.addView(close,new LinearLayout.LayoutParams(dp(110),-2));root.addView(header);
        status=text(session.isEmpty()?"LOCAL ENGINE  ·  Not paired":"LOCAL ENGINE  ·  Session available",15,muted,true);root.addView(status);
        LinearLayout content=new LinearLayout(this);content.setOrientation(LinearLayout.HORIZONTAL);
        ScrollView railScroll=new ScrollView(this);actions=new LinearLayout(this);actions.setOrientation(LinearLayout.VERTICAL);railScroll.addView(actions);content.addView(railScroll,new LinearLayout.LayoutParams(dp(Math.max(148,Math.min(220,getResources().getConfiguration().screenWidthDp/4))),-1));
        actions.addView(button("Command center / visual",()->startActivity(new Intent(this,MissionGraphActivity.class))));
        actions.addView(button("Connect local engine",()->pairForm()));
        actions.addView(button("Device / live",()->run("device_status","Device / live")));
        actions.addView(button("Project progress",()->run("project_status","Project progress")));
        actions.addView(button("Memory connections",()->run("memory_graph","Memory connections")));
        actions.addView(button("Hardware matrix",()->run("hardware_capabilities","Hardware matrix")));
        actions.addView(button("Engineering rigs",()->run("rig_registry","Engineering rigs")));
        actions.addView(button("Tool registry",()->run("resource_registry","Tool registry")));
        actions.addView(button("GitHub / main",()->run("github_head","GitHub / main")));
        actions.addView(button("Local runtime scan",()->run("runtime_inventory","Local runtime scan")));
        actions.addView(button("Run local npm diagnostic",()->run("npm_diagnostic","Local npm diagnostic")));
        LinearLayout detail=new LinearLayout(this);detail.setOrientation(LinearLayout.VERTICAL);detail.setPadding(dp(18),0,0,0);
        heading=text("Connect local engine",25,ink,true);detail.addView(heading);
        LinearLayout connect=new LinearLayout(this);connect.setOrientation(LinearLayout.HORIZONTAL);code=new EditText(this);code.setHint("8-digit pairing code");code.setTextColor(ink);code.setHintTextColor(muted);code.setInputType(InputType.TYPE_CLASS_NUMBER|InputType.TYPE_NUMBER_VARIATION_PASSWORD);code.setSingleLine(true);connect.addView(code,new LinearLayout.LayoutParams(0,-2,1));pair=button("Pair",()->pair());connect.addView(pair,new LinearLayout.LayoutParams(dp(100),-2));detail.addView(connect);
        ScrollView outScroll=new ScrollView(this);output=text("Generate a one-time code in the private EvoXTV Termux workspace. No GitHub credential is entered here. The bridge only permits approved read tools.",17,ink,false);output.setTextIsSelectable(false);outScroll.addView(output);detail.addView(outScroll,new LinearLayout.LayoutParams(-1,0,1));content.addView(detail,new LinearLayout.LayoutParams(0,-1,1));
        root.addView(content,new LinearLayout.LayoutParams(-1,0,1));setContentView(root);if(!session.isEmpty()){if(getIntent().getBooleanExtra("runtime",false))run("runtime_inventory","Local runtime scan");else run("device_status","Device / live");}else if(getIntent().getBooleanExtra("runtime",false))pairForm();else actions.getChildAt(0).requestFocus();
    }
    void pairForm(){heading.setText("Connect local engine");code.setVisibility(View.VISIBLE);pair.setVisibility(View.VISIBLE);output.setText("Enter the one-time local code. Pairing is only valid on this TV. The session is temporary.");code.requestFocus();}
    JSONObject post(String path,JSONObject body,String token)throws Exception{
        HttpURLConnection c=(HttpURLConnection)new URL(BASE+path).openConnection();c.setInstanceFollowRedirects(false);c.setConnectTimeout(3000);c.setReadTimeout(40000);c.setRequestMethod("POST");c.setDoOutput(true);c.setRequestProperty("Content-Type","application/json");if(!token.isEmpty())c.setRequestProperty("Authorization","Bearer "+token);
        try{byte[] payload=body.toString().getBytes(StandardCharsets.UTF_8);try(OutputStream o=c.getOutputStream()){o.write(payload);}int rc=c.getResponseCode();InputStream s=rc==200?c.getInputStream():c.getErrorStream();ByteArrayOutputStream bytes=new ByteArrayOutputStream();if(s!=null)try(InputStream in=s){byte[] a=new byte[4096];int n;while((n=in.read(a))!=-1){if(bytes.size()+n>2000000)throw new IOException("Response limit");bytes.write(a,0,n);}}if(rc!=200)throw new IOException("Local bridge HTTP "+rc);return new JSONObject(new String(bytes.toByteArray(),StandardCharsets.UTF_8));}finally{c.disconnect();}
    }
    JSONObject request(String method,JSONObject params)throws Exception{return new JSONObject().put("jsonrpc","2.0").put("id",1).put("method",method).put("params",params);}
    void pair(){if(busy)return;String entered=code.getText().toString();if(!entered.matches("[0-9]{8}")){output.setText("Enter a valid eight-digit code.");return;}code.setText("");busy=true;status.setText("LOCAL ENGINE  ·  Pairing");worker.execute(()->{try{String newSession=post("/pair",new JSONObject().put("code",entered),"").getString("token");JSONObject init=post("/mcp",request("initialize",new JSONObject().put("protocolVersion","2025-06-18")),newSession);JSONObject list=post("/mcp",request("tools/list",new JSONObject()),newSession);int count=list.getJSONObject("result").getJSONArray("tools").length();if(!init.has("result")||count<1)throw new IOException("MCP negotiation failed");session=newSession;runOnUiThread(()->{busy=false;status.setText("LOCAL ENGINE  ·  Connected / "+count+" tools");code.setVisibility(View.GONE);pair.setVisibility(View.GONE);output.setText("MCP session established. Select a live device or repository tool.");actions.getChildAt(2).requestFocus();});}catch(Exception e){runOnUiThread(()->{busy=false;status.setText("LOCAL ENGINE  ·  Not paired");output.setText("Pairing failed: "+e.getMessage());});}});}
    void run(String tool,String name){if(busy)return;if(session.isEmpty()){pairForm();return;}heading.setText(name);code.setVisibility(View.GONE);pair.setVisibility(View.GONE);output.setText("Reading "+name+"…");busy=true;worker.execute(()->{try{JSONObject params=new JSONObject().put("name",tool).put("arguments",new JSONObject());JSONObject result=post("/mcp",request("tools/call",params),session).getJSONObject("result");String raw=result.getJSONArray("content").getJSONObject(0).getString("text");boolean error=result.optBoolean("isError");String rendered=error?"HOLD  /  "+raw:format(tool,new JSONObject(raw));runOnUiThread(()->{busy=false;status.setText("LOCAL ENGINE  ·  Connected");output.setText(rendered);});}catch(Exception e){runOnUiThread(()->{busy=false;output.setText("Unavailable: "+e.getMessage());status.setText("LOCAL ENGINE  ·  Check connection");});}});}
    String format(String tool,JSONObject j)throws Exception{
        if(tool.equals("device_status"))return "LIVE DEVICE READING\n\nModel   "+j.optString("model")+"\nAndroid   "+j.optString("android")+" / API "+j.optString("api")+"\nHardware   "+j.optString("hardware")+"\nFirmware   "+j.optString("firmware_family")+"\nGLES   "+j.optString("gles")+"\n\nSource: "+j.optString("source");
        if(tool.equals("project_status")){JSONObject q=j.getJSONObject("queue");return "REPOSITORY SNAPSHOT  /  "+j.optString("date")+"\n\n"+q.optInt("evaluated")+" / "+q.optInt("total")+" work orders evaluated\n\n"+q.optInt("PASS")+" PASS  ·  "+q.optInt("PARTIAL")+" PARTIAL\n"+q.optInt("HOLD")+" HOLD  ·  "+q.optInt("QUEUED")+" QUEUED\n\n"+j.optString("checkpoint")+"\n\nThis is cached evidence, not live GitHub.";}
        if(tool.equals("memory_graph")){JSONArray n=j.getJSONArray("nodes"),edges=j.getJSONArray("edges");StringBuilder t=new StringBuilder(n.length()+" NODES  /  "+edges.length()+" CONNECTIONS\n\n");for(int i=0;i<n.length();i++)t.append("•  ").append(n.getJSONObject(i).optString("file")).append('\n');return t.toString();}
        if(tool.equals("github_head"))return j.toString(2);
        JSONArray items=j.optJSONArray(tool.equals("hardware_capabilities")?"features":tool.equals("rig_registry")?"rigs":"resources");if(items==null)return j.toString(2);StringBuilder t=new StringBuilder(items.length()+" RECORDS\n\n");for(int i=0;i<items.length();i++){JSONObject x=items.getJSONObject(i);t.append(x.optString("title",x.optString("name"))).append("  /  ").append(x.optString("status")).append('\n');String note=x.optString("evidence",x.optString("note"));if(!note.isEmpty())t.append(note).append('\n');t.append('\n');}return t.toString();
    }
    @Override protected void onDestroy(){worker.shutdownNow();super.onDestroy();}
}

