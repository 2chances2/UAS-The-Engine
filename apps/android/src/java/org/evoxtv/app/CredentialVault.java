package org.evoxtv.app;
import android.content.*;
import android.security.keystore.*;
import android.util.Base64;
import java.security.KeyStore;
import javax.crypto.*;
import javax.crypto.spec.GCMParameterSpec;
import java.nio.charset.StandardCharsets;
final class CredentialVault {
 private final Context c; private static final String ALIAS="evoxtv-vault-v1";
 CredentialVault(Context context){c=context.getApplicationContext();}
 private SharedPreferences prefs(){return c.getSharedPreferences("encrypted_credentials",Context.MODE_PRIVATE);}
 private SecretKey key()throws Exception{
  KeyStore k=KeyStore.getInstance("AndroidKeyStore");k.load(null);
  if(!k.containsAlias(ALIAS)){KeyGenerator g=KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES,"AndroidKeyStore");g.init(new KeyGenParameterSpec.Builder(ALIAS,KeyProperties.PURPOSE_ENCRYPT|KeyProperties.PURPOSE_DECRYPT).setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).setKeySize(256).build());g.generateKey();}
  return (SecretKey)k.getKey(ALIAS,null);
 }
 synchronized void put(String name,String value)throws Exception{
  Cipher x=Cipher.getInstance("AES/GCM/NoPadding");x.init(Cipher.ENCRYPT_MODE,key());x.updateAAD(name.getBytes(StandardCharsets.UTF_8));
  byte[] bytes=x.doFinal(value.getBytes(StandardCharsets.UTF_8));
  if(!prefs().edit().putString(name,Base64.encodeToString(x.getIV(),Base64.NO_WRAP)+":"+Base64.encodeToString(bytes,Base64.NO_WRAP)).commit())throw new java.io.IOException("Vault write failed");
 }
 synchronized String get(String name)throws Exception{
  String v=prefs().getString(name,"");if(v.isEmpty())return "";String[] a=v.split(":",-1);if(a.length!=2)throw new java.io.IOException("Invalid vault record");
  Cipher x=Cipher.getInstance("AES/GCM/NoPadding");x.init(Cipher.DECRYPT_MODE,key(),new GCMParameterSpec(128,Base64.decode(a[0],Base64.NO_WRAP)));x.updateAAD(name.getBytes(StandardCharsets.UTF_8));return new String(x.doFinal(Base64.decode(a[1],Base64.NO_WRAP)),StandardCharsets.UTF_8);
 }
 synchronized void clear(String name){prefs().edit().remove(name).commit();}
 boolean has(String name){return prefs().contains(name);}
}

