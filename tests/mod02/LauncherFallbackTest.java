package com.chipop.kiemvongoffline;
import java.io.*;
import java.nio.file.*;
import java.util.*;
public final class LauncherFallbackTest {
    static final String SHA = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
    interface Checked { void run() throws Exception; }
    static void rejected(Checked c,String name) throws Exception {
        try { c.run(); } catch (IOException expected) {
            System.out.println("PASS "+name); return;
        }
        throw new AssertionError("Expected rejection: "+name);
    }
    static void check(boolean ok,String name) {
        if(!ok) throw new AssertionError(name);
        System.out.println("PASS "+name);
    }
    public static void main(String[] args) throws Exception {
        File root=Files.createTempDirectory("kvgh-strict").toFile();
        File imp=new File(root,"import"),ext=new File(root,"ext"),in=new File(root,"int");
        imp.mkdir();
        File base=new File(imp,"com.chipop.kiemvongoffline-20261219T094146Z-1-001.zip");
        File audio=new File(imp,"KVGH-audio-supplement.zip");
        List<ChainManifest.Entry> valid=Arrays.asList(new ChainManifest.Entry("patch/gui.bdd",1,SHA));
        check(ReleaseLauncherHook.stageIfImported(imp,ext,in,Collections.emptyList()) && !ext.exists(), "no missing resources: no transfer");
        rejected(()->ReleaseLauncherHook.stageIfImported(imp,ext,in,valid),"missing ZIPs rejected");
        Files.write(base.toPath(),new byte[]{1});
        rejected(()->ReleaseLauncherHook.stageIfImported(imp,ext,in,valid),"missing audio ZIP rejected");
        Files.write(audio.toPath(),new byte[]{2});
        rejected(()->ReleaseLauncherHook.stageIfImported(imp,ext,in,Arrays.asList(new ChainManifest.Entry("save.db",1,SHA))),"non-resource path rejected");
        rejected(()->ReleaseLauncherHook.stageIfImported(imp,ext,in,Arrays.asList(new ChainManifest.Entry("patch/../save.bdd",1,SHA))),"unsafe path rejected");
        ext.mkdir(); in.mkdir();
        File saved=new File(ext,"sentinel"); Files.write(saved.toPath(),new byte[]{7,8,9});
        rejected(()->ReleaseLauncherHook.stageIfImported(imp,ext,in,valid),"corrupt ZIP rejected");
        check(Arrays.equals(Files.readAllBytes(saved.toPath()),new byte[]{7,8,9}) && ext.list().length==1 && in.list().length==0,"existing staging intact; no unverified writes");
        check(ReleaseLauncherHook.stageAutomatically(imp,ext,in,Collections.emptyList()),"already installed: no automatic transfer");
        rejected(()->ReleaseLauncherHook.stageAutomatically(imp,ext,in,valid),"automatic mode rejects corrupt cached ZIPs");
        File delta=new File(imp,ReleaseZipSource.DELTA_NAME); Files.write(delta.toPath(),new byte[]{3});
        File keep=new File(imp,"keep.txt"); Files.write(keep.toPath(),new byte[]{9});
        ReleaseLauncherHook.cleanupAfterCommit(imp);
        check(!base.exists() && !audio.exists() && !delta.exists() && keep.isFile() && saved.isFile(),"post-commit cleanup deletes only the three temporary ZIPs");
    }
}
