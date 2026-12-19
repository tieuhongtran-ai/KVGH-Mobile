package com.chipop.kiemvongoffline;

import java.io.File;
import java.nio.file.Files;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

public final class AutomaticReleaseTest {
    public static void main(String[] args) throws Exception {
        File root = new File(args[1]);
        if (!root.mkdir()) throw new IllegalStateException("Test root must be new");
        File downloads = new File(root, "downloads");
        File ext = new File(root, "ext");
        File in = new File(root, "int");
        List<ChainManifest.Entry> rows = new ArrayList<>();
        for (String line : Files.readAllLines(new File(args[0]).toPath(), StandardCharsets.UTF_8)) {
            String[] p = line.split("\\t");
            rows.add(new ChainManifest.Entry(p[0], Long.parseLong(p[1]), p[2]));
        }
        if (rows.size() != 523) throw new AssertionError("Wrong manifest");
        if (!ReleaseLauncherHook.stageAutomatically(downloads, ext, in, rows))
            throw new AssertionError("Automatic transport did not stage");
        long bytes = 0;
        for (ChainManifest.Entry e : rows) {
            File f = new File(e.path.startsWith("patch/") ? ext : in,
                              e.path + "." + e.sha256.substring(0, 16));
            if (!f.isFile() || f.length() != e.size) throw new AssertionError(e.path);
            bytes += f.length();
        }
        if (bytes != 1879672988L) throw new AssertionError("Wrong staged size");
        System.out.println("PASS anonymous HTTPS download and automatic verified staging: 523/523");
        ReleaseLauncherHook.cleanupAfterCommit(downloads);
        if (downloads.list().length != 0) throw new AssertionError("ZIP cleanup failed");
        System.out.println("PASS isolated post-commit cleanup function; real Android commit not invoked");
    }
}
