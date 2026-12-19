package com.chipop.kiemvongoffline;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/** Release-only data transport. Stock manifest and ChainStore commit remain unchanged. */
final class ReleaseLauncherHook {
    private ReleaseLauncherHook() {}

    static boolean stageIfImported(File privateImportDir, File stageExt, File stageInt,
                                   List<ChainManifest.Entry> entries) throws IOException {
        if (entries.isEmpty()) return true;
        File base = new File(privateImportDir, "com.chipop.kiemvongoffline-20261219T094146Z-1-001.zip");
        File audio = new File(privateImportDir, "KVGH-audio-supplement.zip");
        if (!base.isFile() || !audio.isFile())
            throw new IOException("Missing authorized DATA ZIPs. Import both release archives. Original download source disabled.");
        List<ChainReleaseImport.Resource> resources = new ArrayList<>();
        for (ChainManifest.Entry e : entries) {
            try {
                resources.add(new ChainReleaseImport.Resource(e.path, e.size, e.sha256));
            } catch (IllegalArgumentException invalid) {
                throw new IOException("Invalid release manifest resource", invalid);
            }
        }
        if ((!stageExt.isDirectory() && !stageExt.mkdirs()) ||
            (!stageInt.isDirectory() && !stageInt.mkdirs())) throw new IOException("Cannot create staging roots");
        ChainReleaseImport.stageAuthorized(base, audio, stageExt, stageInt, resources);
        return true;
    }
}
