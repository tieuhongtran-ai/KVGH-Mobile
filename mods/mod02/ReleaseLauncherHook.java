package com.chipop.kiemvongoffline;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;

/** Optional authorized ZIP staging. Never replaces stock verification or commit. */
final class ReleaseLauncherHook {
    private static final Logger LOG = Logger.getLogger(ReleaseLauncherHook.class.getName());
    private ReleaseLauncherHook() {}

    static boolean stageIfImported(File privateImportDir, File stageExt, File stageInt,
                                   List<ChainManifest.Entry> entries) {
        File base = new File(privateImportDir, "com.chipop.kiemvongoffline-20261219T094146Z-1-001.zip");
        File audio = new File(privateImportDir, "KVGH-audio-supplement.zip");
        if (!base.isFile() || !audio.isFile() || entries.isEmpty()) return false;
        List<ChainReleaseImport.Resource> resources = new ArrayList<>();
        for (ChainManifest.Entry e : entries) {
            if (!(e.path.startsWith("patch/") || e.path.startsWith("audio/"))) return false;
            try {
                resources.add(new ChainReleaseImport.Resource(e.path, e.size, e.sha256));
            } catch (IllegalArgumentException invalid) {
                return false;
            }
        }
        try {
            if ((!stageExt.isDirectory() && !stageExt.mkdirs()) ||
                (!stageInt.isDirectory() && !stageInt.mkdirs())) return false;
            ChainReleaseImport.stageAuthorized(base, audio, stageExt, stageInt, resources);
            return true;
        } catch (IOException importFailure) {
            // Stock downloader will verify/reuse valid staging and handle repair.
            // Do not delete stock staging, modify its manifest or bypass checks.
            LOG.warning("Optional release import failed; using original download flow.");
            return false;
        }
    }
}
