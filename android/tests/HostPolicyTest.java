package org.evoxtv.app;
import java.security.*;
import java.nio.charset.StandardCharsets;
public final class HostPolicyTest {
    static final long NOW=1800000000L;
    static KeyPair key;
    static int count;
    static byte[] bytes(String s){return s.getBytes(StandardCharsets.US_ASCII);}
    static byte[] sign(byte[] p,KeyPair k)throws Exception{Signature s=Signature.getInstance("SHA256withECDSA");s.initSign(k.getPrivate());s.update(p);return s.sign();}
    static String plan(String action){return "EVOTVX1|2|1799999900|1800000100|"+action;}
    static void check(String name,String expected,String actual){if(!expected.equals(actual))throw new AssertionError(name+": "+actual);System.out.println("PASS "+name);count++;}
    static void run(String name,String expected,String p,long seq,HostPolicy.State state)throws Exception{byte[] b=bytes(p);check(name,expected,HostPolicy.evaluate(b,sign(b,key),key.getPublic(),NOW,seq,state));}
    public static void main(String[] args)throws Exception{
        KeyPairGenerator g=KeyPairGenerator.getInstance("EC");g.initialize(256);key=g.generateKeyPair();
        HostPolicy.State good=new HostPolicy.State(30,0,4096,512,true);
        run("status","ELIGIBLE_READ_ONLY",plan("READ_STATUS"),1,good);
        run("display","ELIGIBLE_READ_ONLY",plan("READ_DISPLAY"),1,good);
        run("capabilities","ELIGIBLE_READ_ONLY",plan("READ_CAPABILITIES"),1,good);
        run("sample","ELIGIBLE_LOCAL_SAMPLE",plan("SAMPLE_LOCAL"),1,good);
        run("no consent","HOLD_CONSENT",plan("SAMPLE_LOCAL"),1,new HostPolicy.State(30,0,4096,512,false));
        run("hot","HOLD_RESOURCES",plan("SAMPLE_LOCAL"),1,new HostPolicy.State(30,3,4096,512,true));
        run("unknown thermal","HOLD_RESOURCES",plan("SAMPLE_LOCAL"),1,new HostPolicy.State(30,-1,4096,512,true));
        run("low RAM","HOLD_RESOURCES",plan("SAMPLE_LOCAL"),1,new HostPolicy.State(30,0,4096,127,true));
        run("low storage","HOLD_RESOURCES",plan("SAMPLE_LOCAL"),1,new HostPolicy.State(30,0,511,512,true));
        run("old API","HOLD_API",plan("READ_STATUS"),1,new HostPolicy.State(25,0,4096,512,true));
        run("replay","HOLD_REPLAY",plan("READ_STATUS"),2,good);
        run("expired","HOLD_TIME","EVOTVX1|2|1799999800|1799999900|READ_STATUS",1,good);
        run("future","HOLD_TIME","EVOTVX1|2|1800000001|1800000100|READ_STATUS",1,good);
        run("excess lifetime","HOLD_TIME","EVOTVX1|2|1799999900|1800090000|READ_STATUS",1,good);
        run("unknown op","HOLD_OPERATION",plan("EXEC_SHELL"),1,good);
        run("extra field","HOLD_FORMAT",plan("READ_STATUS|extra"),1,good);
        byte[] b=bytes(plan("READ_STATUS"));
        check("tampered","HOLD_SIGNATURE",HostPolicy.evaluate(bytes(plan("READ_DISPLAY")),sign(b,key),key.getPublic(),NOW,1,good));
        check("wrong key","HOLD_SIGNATURE",HostPolicy.evaluate(b,sign(b,g.generateKeyPair()),key.getPublic(),NOW,1,good));
        check("no trust key","HOLD_INPUT",HostPolicy.evaluate(b,sign(b,key),null,NOW,1,good));
        System.out.println("TOTAL PASS "+count);
    }
}
