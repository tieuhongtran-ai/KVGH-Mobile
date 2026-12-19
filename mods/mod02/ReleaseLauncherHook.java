package com.chipop.kiemvongoffline;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/** Import previously authorized release ZIPs into stock chain staging.
 * The original downloader still verifies every entry and the stock installer commits it.
 */
final class ReleaseLauncherHook {
    private ReleaseLauncherHook() {}
    static boolean stageIfImported(File privateImportDir, File stageExt, File stageInt,
                                   List<ChainManifest.Entry> entries) throws IOException {
        File base = new File(privateImportDir, "com.chipop.kiemvongoffline-20261219T094146Z-1-001.zip");
        File audio = new File(privateImportDir, "KVGH-audio-supplement.zip");
        if (!base.exists() && !audio.exists()) return false;
        if (!base.isFile() || !audio.isFile()) throw new IOException("Both authorized DATA ZIPs are required");
        List<ChainReleaseImport.Resource> resources = new ArrayList<>();
        for (ChainManifest.Entry e : entries) {
            if (!(e.path.startsWith("patch/") || e.path.startsWith("audio/"))) return false;
            resources.add(new ChainReleaseImport.Resource(e.path, e.size, e.sha256));
        }
        if (resources.isEmpty()) return false;
        if ((!stageExt.isDirectory() && !stageExt.mkdirs()) ||
            (!stageInt.isDirectory() && !stageInt.mkdirs())) throw new IOException("Cannot create staging roots");
        ChainReleaseImport.stageAuthorized(base, audio, stageExt, stageInt, resources);
        return true;
    }
}
