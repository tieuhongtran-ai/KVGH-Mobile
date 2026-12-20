package com.chipop.kiemvongoffline;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/** Release-only data transport. Stock manifest and ChainStore commit remain unchanged. */
final class ReleaseLauncherHook {
    private ReleaseLauncherHook() {}

    private static synchronized void event(File importDir, String event) {
        try {
            File dir = importDir.getParentFile();
            if (dir == null || (!dir.isDirectory() && !dir.mkdirs())) return;
            File log = new File(dir, "hkgh_r4_data.log");
            try (java.io.FileOutputStream out = new java.io.FileOutputStream(log,
                    !event.equals("BEGIN"))) {
                out.write((event + "\n").getBytes(java.nio.charset.StandardCharsets.US_ASCII));
            }
        } catch (IOException | SecurityException ignored) {}
    }

    /** Invoked by launcher worker; missing archives are downloaded, never by old transport. */
    static boolean stageAutomatically(File privateImportDir, File stageExt, File stageInt,
                                      List<ChainManifest.Entry> entries) throws IOException {
        if (entries.isEmpty()) return true;
        event(privateImportDir, "BEGIN");
        try {
        for (ChainManifest.Entry e : entries) {
            try {
                new ChainReleaseImport.Resource(e.path, e.size, e.sha256);
            } catch (IllegalArgumentException invalid) {
                throw new IOException("Invalid release manifest resource", invalid);
            }
        }
        if (!privateImportDir.isDirectory() && !privateImportDir.mkdirs())
            throw new IOException("Cannot create DATA download directory");
        File base = new File(privateImportDir, "com.chipop.kiemvongoffline-mod01.zip");
        File audio = new File(privateImportDir, "KVGH-audio-supplement.zip");
        long needed = (base.exists() ? 0L : ReleaseZipSource.SIZE)
                    + (audio.exists() ? 0L : ReleaseZipSource.SUPPLEMENT_SIZE);
        if (privateImportDir.getUsableSpace() < needed)
            throw new IOException("Not enough free space to download DATA");
        if (!base.exists()) ReleaseZipSource.download(base);
        ReleaseZipSource.verifyArchive(base);
        event(privateImportDir, "BASE_OK");
        if (!audio.exists()) ReleaseZipSource.downloadSupplement(audio);
        ReleaseZipSource.verifySupplement(audio);
        event(privateImportDir, "AUDIO_OK");
        List<ChainReleaseImport.Resource> resources = resourcePlan(entries);
        if (ChainReleaseImport.needsDelta(base, audio, resources)) {
            File delta = new File(privateImportDir, ReleaseZipSource.DELTA_NAME);
            event(privateImportDir, "DELTA_REQUIRED");
            if (!delta.exists()) {
                if (privateImportDir.getUsableSpace() < ReleaseZipSource.DELTA_SIZE)
                    throw new IOException("Not enough free space for B277 DATA supplement");
                ReleaseZipSource.downloadDelta(delta);
            }
            ReleaseZipSource.verifyDelta(delta);
            event(privateImportDir, "DELTA_OK");
        }
        boolean result = stageIfImported(privateImportDir, stageExt, stageInt, entries);
        event(privateImportDir, "STAGE_OK");
        return result;
        } catch (IOException failure) {
            event(privateImportDir, "ERROR_IOException");
            throw failure;
        } catch (SecurityException failure) {
            event(privateImportDir, "ERROR_SecurityException");
            throw failure;
        } catch (RuntimeException failure) {
            event(privateImportDir, "ERROR_RuntimeException");
            throw failure;
        }
    }

    /** Only called after the original ChainStore commits successfully. */
    static void cleanupAfterCommit(File privateImportDir) {
        event(privateImportDir, "COMMIT_OK");
        try {
            new File(privateImportDir, "com.chipop.kiemvongoffline-mod01.zip").delete();
            new File(privateImportDir, "KVGH-audio-supplement.zip").delete();
            new File(privateImportDir, ReleaseZipSource.DELTA_NAME).delete();
        } catch (SecurityException ignored) {
            // Cleanup is best-effort and must not invalidate an installed chain.
        }
    }

    static boolean stageIfImported(File privateImportDir, File stageExt, File stageInt,
                                   List<ChainManifest.Entry> entries) throws IOException {
        if (entries.isEmpty()) return true;
        File base = new File(privateImportDir, "com.chipop.kiemvongoffline-mod01.zip");
        File audio = new File(privateImportDir, "KVGH-audio-supplement.zip");
        if (!base.isFile() || !audio.isFile())
            throw new IOException("Missing authorized DATA ZIPs. Import both release archives. Original download source disabled.");
        List<ChainReleaseImport.Resource> resources = resourcePlan(entries);
        if ((!stageExt.isDirectory() && !stageExt.mkdirs()) ||
            (!stageInt.isDirectory() && !stageInt.mkdirs())) throw new IOException("Cannot create staging roots");
        ReleaseZipSource.verifyArchive(base);
        ReleaseZipSource.verifySupplement(audio);
        File delta = null;
        if (ChainReleaseImport.needsDelta(base,audio,resources)) {
            delta = new File(privateImportDir, ReleaseZipSource.DELTA_NAME);
            if (!delta.isFile()) throw new IOException("Missing verified B277 DATA supplement");
            ReleaseZipSource.verifyDelta(delta);
        }
        ChainReleaseImport.stageVerified(base,audio,delta,stageExt,stageInt,resources);
        return true;
    }

    private static List<ChainReleaseImport.Resource> resourcePlan(List<ChainManifest.Entry> entries) throws IOException {
        List<ChainReleaseImport.Resource> resources = new ArrayList<>();
        for (ChainManifest.Entry e : entries) {
            try {
                resources.add(new ChainReleaseImport.Resource(e.path, e.size, e.sha256));
            } catch (IllegalArgumentException invalid) {
                throw new IOException("Invalid release manifest resource", invalid);
            }
        }
        return resources;
    }
}
