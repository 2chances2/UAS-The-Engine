package org.evoxtv.app;
import android.content.Context;
import android.content.ContentValues;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;
final class EvidenceStore extends SQLiteOpenHelper {
    EvidenceStore(Context c){super(c,"evidence-local.db",null,1);}
    @Override public void onCreate(SQLiteDatabase d){d.execSQL("CREATE TABLE samples (id INTEGER PRIMARY KEY, observed INTEGER NOT NULL, ram_mib INTEGER NOT NULL, free_mib INTEGER NOT NULL, thermal INTEGER NOT NULL)");}
    @Override public void onUpgrade(SQLiteDatabase d,int a,int b){throw new IllegalStateException("Unsupported schema migration");}
    void record(Context c){
        SQLiteDatabase d=getWritableDatabase();ContentValues v=new ContentValues();
        v.put("observed",System.currentTimeMillis());v.put("ram_mib",Diagnostics.memory(c)[1]);v.put("free_mib",Diagnostics.freeMiB(c));v.put("thermal",Diagnostics.thermal(c));
        d.beginTransaction();try{d.insertOrThrow("samples",null,v);d.execSQL("DELETE FROM samples WHERE id NOT IN (SELECT id FROM samples ORDER BY id DESC LIMIT 168)");d.setTransactionSuccessful();}finally{d.endTransaction();}
    }
    String summary(){
        try(Cursor c=getReadableDatabase().rawQuery("SELECT COUNT(*), MAX(observed) FROM samples",null)){
            if(c.moveToFirst())return c.getInt(0)+" samples (max 168); last: "+(c.isNull(1)?"none":new java.util.Date(c.getLong(1)).toString());
        }return "Unavailable";
    }
    void clear(){getWritableDatabase().delete("samples",null,null);}
}
