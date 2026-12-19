package com.chipop.kiemvongoffline;
import java.io.*;
import java.nio.file.*;
import java.util.*;
public final class LauncherFallbackTest {
    static final String SHA = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
    static void check(boolean ok, String name) {
        if (!ok) throw new AssertionError(name);
        System.out.println("PASS " + name);
    }
    public static void main(String[] args) throws Exception {
        File root = Files.createTempDirectory("kvgh-hook").toFile();
        File imp = new File(root,"import"), ext = new File(root,"ext"), in = new File(root,"int");
        imp.mkdir();
        File base = new File(imp,"com.chipop.kiemvongoffline-20261219T094146Z-1-001.zip");
        File audio = new File(imp,"KVGH-audio-supplement.zip");
        List<ChainManifest.Entry> valid=Arrays.asList(new ChainManifest.Entry("patch/gui.bdd",1,SHA));
        check(!ReleaseLauncherHook.stageIfImported(imp,ext,in,valid) && !ext.exists() && !in.exists(),
              "no archives: original flow, no staging writes");
        Files.write(base.toPath(),new byte[]{1});
        check(!ReleaseLauncherHook.stageIfImported(imp,ext,in,valid) && !ext.exists(),
              "one archive: original flow, no staging writes");
        Files.write(audio.toPath(),new byte[]{2});
        check(!ReleaseLauncherHook.stageIfImported(imp,ext,in,Collections.emptyList()) && !ext.exists(),
              "empty chain: original flow");
        check(!ReleaseLauncherHook.stageIfImported(imp,ext,in,Arrays.asList(new ChainManifest.Entry("save.db",1,SHA))) && !ext.exists(),
              "non-resource path: original flow");
        check(!ReleaseLauncherHook.stageIfImported(imp,ext,in,Arrays.asList(new ChainManifest.Entry("patch/../save.bdd",1,SHA))) && !ext.exists(),
              "unsafe path: original flow");
        ext.mkdir(); in.mkdir();
        File saved=new File(ext,"sentinel"); Files.write(saved.toPath(),new byte[]{7,8,9});
        check(!ReleaseLauncherHook.stageIfImported(imp,ext,in,valid) && Arrays.equals(Files.readAllBytes(saved.toPath()),new byte[]{7,8,9}),
              "corrupt import: original flow, existing staging preserved");
        check(ext.list().length==1 && in.list().length==0, "no unverified staged resources");
    }
}
