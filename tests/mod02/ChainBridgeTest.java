package com.chipop.kiemvongoffline;
import java.io.*;
import java.nio.file.*;
import java.util.*;
public class ChainBridgeTest {
    public static void main(String[] args) throws Exception {
        File base = new File(args[0]), audio = new File(args[1]), root = new File(args[2]);
        File ext = new File(root,"ext"), in = new File(root,"int");
        ext.mkdir(); in.mkdir();
        List<ChainReleaseImport.Resource> rows = new ArrayList<>();
        for (String line : Files.readAllLines(new File(args[3]).toPath())) {
            String[] p = line.split("\t"); rows.add(new ChainReleaseImport.Resource(p[0],Long.parseLong(p[1]),p[2]));
        }
        int a = ChainReleaseImport.stageVerified(base,audio,ext,in,rows);
        if (a != 453) throw new AssertionError(a);
        for (ChainReleaseImport.Resource r : rows) {
            File f = new File(r.path.startsWith("patch/")?ext:in,r.path+"."+r.sha.substring(0,16));
            if (!f.isFile() || f.length()!=r.size) throw new AssertionError(r.path);
        }
        System.out.println("PASS 453 staged, exact original naming and routing");
        if (ChainReleaseImport.stageVerified(base,audio,ext,in,rows)!=453) throw new AssertionError();
        System.out.println("PASS existing verified staging reused");
        ChainReleaseImport.Resource first=rows.get(0);
        File dest=new File(ext,first.path+"."+first.sha.substring(0,16));
        try(RandomAccessFile f=new RandomAccessFile(dest,"rw")) {int b=f.read(); f.seek(0);f.write(b^1);}
        try {ChainReleaseImport.stageVerified(base,audio,ext,in,rows);throw new AssertionError("accepted invalid staged data");}
        catch(IOException expected) {if(!expected.getMessage().contains("Existing invalid"))throw expected;}
        System.out.println("PASS same-size corrupt staging rejected");
        try {new ChainReleaseImport.Resource("patch/../save.bdd",1,first.sha);throw new AssertionError();}
        catch(IllegalArgumentException expected) {}
        System.out.println("PASS unsafe paths rejected");
    }
}
