package org.evoxtv.app;
public final class AiBudgetTest {
 public static void main(String[] args){
  check(383,0,4,0,0); check(1024,4,4,0,0);
  check(768,-1,4,1,256); check(767,0,4,1,256);
  check(1024,2,4,1,256); check(1024,0,1,1,256);
  check(768,0,2,2,512);
  System.out.println("7 budget cases PASS");
 }
 static void check(long m,int h,int c,int t,int n){
  AiBudget b=AiBudget.choose(m,h,c);
  if(b.threads!=t||b.context!=n||b.allowed()!=(t>0))throw new AssertionError();
 }
}
