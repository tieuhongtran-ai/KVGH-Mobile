package com.chipop.kiemvongoffline;
import java.io.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.security.*;
import java.util.*;
public final class B277ReleaseTest {
    public static void main(String[] args) throws Exception {
        File root=new File(args[1]); if (!root.mkdir()) throw new IOException("Root exists");
        File imp=new File(root,"downloads"), ext=new File(root,"ext"), in=new File(root,"int");
        List<ChainManifest.Entry> rows=new ArrayList<>();
        for(String line:Files.readAllLines(new File(args[0]).toPath(),StandardCharsets.UTF_8)) {
            String[] p=line.split("\\t"); rows.add(new ChainManifest.Entry(p[0],Long.parseLong(p[1]),p[2]));
        }
        if(rows.size()!=616) throw new AssertionError("Wrong B277 resource count");
        if(!ReleaseLauncherHook.stageAutomatically(imp,ext,in,rows)) throw new AssertionError("No stage");
        for(ChainManifest.Entry e:rows) {
            File f=new File(e.path.startsWith("patch/")?ext:in,e.path+"."+e.sha256.substring(0,16));
            if(!f.isFile()||f.length()!=e.size) throw new AssertionError(e.path);
        }
        if(!new File(imp,ReleaseZipSource.DELTA_NAME).isFile()) throw new AssertionError("No delta downloaded");
        System.out.println("PASS actual B277 616/616 resources staged against official manifest");
        ReleaseLauncherHook.cleanupAfterCommit(imp);
        if(imp.list().length!=0) throw new AssertionError("Temporary ZIP cleanup failed");
        System.out.println("PASS all three temporary ZIPs cleaned; Android commit not executed");
    }
}