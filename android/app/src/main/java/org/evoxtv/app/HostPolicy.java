package org.evoxtv.app;
import java.security.PublicKey;
import java.security.Signature;
import java.nio.charset.StandardCharsets;

/** Offline control-plan verifier. No transport, shell, or privileged dispatch. */
public final class HostPolicy {
    public static final class State {
        public final int api, thermal;
        public final long freeMiB, ramMiB;
        public final boolean samplingEnabled;
        public State(int api, int thermal, long freeMiB, long ramMiB, boolean samplingEnabled) {
            this.api=api; this.thermal=thermal; this.freeMiB=freeMiB; this.ramMiB=ramMiB; this.samplingEnabled=samplingEnabled;
        }
    }
    public static String evaluate(byte[] payload, byte[] signature, PublicKey trustedKey, long now, long lastSequence, State state) {
        if(payload==null || payload.length>512 || signature==null || signature.length>256 || trustedKey==null || state==null || now<0 || lastSequence<0) return "HOLD_INPUT";
        try {
            Signature verifier=Signature.getInstance("SHA256withECDSA");
            verifier.initVerify(trustedKey); verifier.update(payload);
            if(!verifier.verify(signature))return "HOLD_SIGNATURE";
        } catch(Exception e){return "HOLD_SIGNATURE";}
        String[] f=new String(payload,StandardCharsets.US_ASCII).split("\\|",-1);
        if(f.length!=5 || !"EVOTVX1".equals(f[0]) || !f[1].matches("[1-9][0-9]{0,17}") || !f[2].matches("[1-9][0-9]{0,17}") || !f[3].matches("[1-9][0-9]{0,17}"))return "HOLD_FORMAT";
        long seq=Long.parseLong(f[1]), issued=Long.parseLong(f[2]), expires=Long.parseLong(f[3]);
        if(seq<=lastSequence)return "HOLD_REPLAY";
        if(issued>now || expires<=now || expires<=issued || expires-issued>86400)return "HOLD_TIME";
        if(state.api<26)return "HOLD_API";
        switch(f[4]) {
            case "READ_STATUS": case "READ_DISPLAY": case "READ_CAPABILITIES":return "ELIGIBLE_READ_ONLY";
            case "SAMPLE_LOCAL":
                if(!state.samplingEnabled)return "HOLD_CONSENT";
                if(state.thermal<0 || state.thermal>2 || state.freeMiB<512 || state.ramMiB<128)return "HOLD_RESOURCES";
                return "ELIGIBLE_LOCAL_SAMPLE";
            default:return "HOLD_OPERATION";
        }
    }
}
