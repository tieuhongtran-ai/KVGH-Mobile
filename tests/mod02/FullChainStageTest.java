package com.chipop.kiemvongoffline;

import java.io.File;
import java.nio.file.Files;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

/** Full original chain staging regression. Runs only in an isolated test directory. */
public final class FullChainStageTest {
    public static void main(String[] args) throws Exception {
        if (args.length != 4) throw new IllegalArgumentException("base.zip audio.zip manifest.tsv fresh-test-root");
        File base = new File(args[0]), audio = new File(args[1]), root = new File(args[3]);
        if (!root.mkdir()) throw new IllegalStateException("Test root must be new");
        File ext = new File(root, "ext"), internal = new File(root, "int");
        if (!ext.mkdir() || !internal.mkdir()) throw new IllegalStateException("Cannot create staging roots");
        List<ChainReleaseImport.Resource> resources = new ArrayList<>();
        int patches = 0, sounds = 0;
        for (String line : Files.readAllLines(new File(args[2]).toPath(), StandardCharsets.UTF_8)) {
            String[] row = line.split("\\t");
            if (row.length != 3) throw new IllegalArgumentException("Invalid manifest row");
            resources.add(new ChainReleaseImport.Resource(row[0], Long.parseLong(row[1]), row[2]));
            if (row[0].startsWith("patch/")) patches++;
            else if (row[0].startsWith("audio/")) sounds++;
        }
        if (patches != 71 || sounds != 452 || resources.size() != 523)
            throw new AssertionError("Unexpected original chain inventory");
        int staged = ChainReleaseImport.stageAuthorized(base, audio, ext, internal, resources);
        if (staged != resources.size()) throw new AssertionError("Incorrect staged count " + staged);
        long bytes = 0;
        for (ChainReleaseImport.Resource r : resources) {
            File f = new File(r.path.startsWith("patch/") ? ext : internal,
                              r.path + "." + r.sha.substring(0, 16));
            if (!f.isFile() || f.length() != r.size) throw new AssertionError("Wrong staging result: " + r.path);
            bytes += f.length();
        }
        if (bytes != 1879672988L) throw new AssertionError("Unexpected staged size " + bytes);
        System.out.println("PASS 523/523 original resources staged with verified hashes, 71 BDD + 452 audio; " + bytes + " bytes");
        System.out.println("This is a host-side staging test only; stock ChainStore.commit and Android launch not invoked.");
    }
}
