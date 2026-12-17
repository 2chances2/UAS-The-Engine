package org.evoxtv.app;
import java.util.HashSet;
import java.util.Set;
import org.json.JSONArray;
/** Deterministic eligibility only; never dispatches actions. */
final class ModuleGate {
    static String evaluate(String kind, JSONArray requires, String[] completed) {
        if ("protected".equals(kind)) return "HOLD_OWNER_REVIEW";
        if ("external".equals(kind)) return "HOLD_EXTERNAL_QUALIFICATION";
        if (!"local".equals(kind) || requires==null || completed==null) return "HOLD_UNKNOWN";
        Set<String> known=new HashSet<>();
        for (String value:completed) if(value!=null)known.add(value);
        for(int i=0;i<requires.length();i++){
            String need=requires.optString(i,"");
            if(need.isEmpty()||!known.contains(need))return "HOLD_DEPENDENCY";
        }
        return "ELIGIBLE_READ_ONLY";
    }
}
