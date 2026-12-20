package com.chipop.kiemvongoffline;

import java.io.*;
import java.net.*;
import java.security.*;
import java.util.*;
import java.util.zip.*;

/** Source adapter for the pinned release. Does not change entitlement or chain checks. */
final class ReleaseZipSource {
    static final String URL = "https://github.com/tieuhongtran-ai/KVGH-Mobile/releases/download/data-v1.0/com.chipop.kiemvongoffline-20261219T094146Z-1-001.zip";
    static final String SUPPLEMENT_URL = "https://github.com/tieuhongtran-ai/KVGH-Mobile/releases/download/data-v1.0/KVGH-audio-supplement.zip";
    static final long SIZE = 1656624492L;
    static final String SHA = "e03b9c34cf95dd2f6d309c26e6485b6d8e21c7954ea213a87323c59f2ec208b7";
    static final String ROOT = "com.chipop.kiemvongoffline/";
    static final class Spec {
        final long size;
        final String sha;
        Spec(long size, String sha) {
            if (size < 0 || !sha.matches("[0-9a-f]{64}")) throw new IllegalArgumentException("Invalid resource digest");
            this.size = size; this.sha = sha;
        }
    }

    private static MessageDigest digest() {
        try { return MessageDigest.getInstance("SHA-256"); }
        catch (NoSuchAlgorithmException e) { throw new AssertionError(e); }
    }
    private static String hex(byte[] bytes) {
        StringBuilder s = new StringBuilder();
        for (byte b : bytes) s.append(String.format(Locale.ROOT, "%02x", b & 255));
        return s.toString();
    }
    private static void checkedCopy(InputStream in, OutputStream out, Spec spec) throws IOException {
        MessageDigest md = digest();
        byte[] buf = new byte[131072];
        long n = 0;
        for (int r; (r = in.read(buf)) != -1;) {
            n += r;
            if (n > spec.size) throw new IOException("Unexpected resource size");
            md.update(buf, 0, r);
            if (out != null) out.write(buf, 0, r);
        }
        if (n != spec.size || !hex(md.digest()).equals(spec.sha))
            throw new IOException("Resource integrity check failed");
    }
    static void verifyArchive(File zip) throws IOException {
        try (InputStream in = new FileInputStream(zip)) {
            checkedCopy(in, null, new Spec(SIZE, SHA));
        }
    }
    /** Download only the pinned public release assets. No embedded credentials. */
    static void download(File target) throws IOException {
        downloadAsset(URL, target, new Spec(SIZE, SHA));
    }
    static void downloadSupplement(File target) throws IOException {
        downloadAsset(SUPPLEMENT_URL, target, new Spec(SUPPLEMENT_SIZE, SUPPLEMENT_SHA));
    }
    static final String DELTA_URL = "https://github.com/tieuhongtran-ai/KVGH-Mobile/releases/download/data-v1.0/KVGH-b277-supplement.zip";
    static final String DELTA_NAME = "KVGH-b277-supplement.zip";
    static final long DELTA_SIZE = 635342405L;
    static final String DELTA_SHA = "aa2e7ad8a4542375a7143d3e3c270726e5dda786c692e611978b5cd92358a27b";
    static void downloadDelta(File target) throws IOException {
        downloadAsset(DELTA_URL,target,new Spec(DELTA_SIZE,DELTA_SHA));
    }
    static void verifyDelta(File zip) throws IOException {
        try (InputStream in = new FileInputStream(zip)) {
            checkedCopy(in,null,new Spec(DELTA_SIZE,DELTA_SHA));
        }
    }
    private static void downloadAsset(String url, File target, Spec spec) throws IOException {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
        c.setConnectTimeout(20000);
        c.setReadTimeout(60000);
        c.setInstanceFollowRedirects(false);
        try {
            for (int i = 0; i < 6; i++) {
                int status = c.getResponseCode();
                if (status == 200) {
                    try (InputStream in = c.getInputStream()) { acceptAsset(in, target, spec); }
                    return;
                }
                if (status == 401 || status == 403 || status == 404)
                    throw new IOException("DATA Release is unavailable or access is denied");
                if (status != 301 && status != 302 && status != 303 && status != 307 && status != 308)
                    throw new IOException("Release HTTP " + status);
                String loc = c.getHeaderField("Location");
                if (loc == null) throw new IOException("Missing redirect");
                java.net.URL next = new java.net.URL(c.getURL(), loc);
                String h = next.getHost().toLowerCase(Locale.ROOT);
                if (!"https".equals(next.getProtocol()) || next.getUserInfo() != null ||
                    !(h.equals("github.com") || h.equals("release-assets.githubusercontent.com") ||
                      h.equals("objects.githubusercontent.com")))
                    throw new IOException("Unapproved release redirect");
                c.disconnect();
                c = (HttpURLConnection) next.openConnection();
                c.setConnectTimeout(20000); c.setReadTimeout(60000);
                c.setInstanceFollowRedirects(false);
            }
            throw new IOException("Too many redirects");
        } finally { c.disconnect(); }
    }
    /** Called with an authorized file-picker stream, or a successful HTTPS response. */
    static void accept(InputStream in, File target) throws IOException {
        acceptAsset(in, target, new Spec(SIZE, SHA));
    }
    private static void acceptAsset(InputStream in, File target, Spec spec) throws IOException {
        if (target.exists()) throw new IOException("Target already exists");
        File part = File.createTempFile("release-", ".part", target.getAbsoluteFile().getParentFile());
        try {
            try (OutputStream out = new FileOutputStream(part)) {
                checkedCopy(in, out, spec);
            }
            if (target.exists() || !part.renameTo(target)) throw new IOException("Cannot install verified ZIP");
        } finally { part.delete(); }
    }

    /** Extract only caller-supplied manifest resources; never save data, licenses or arbitrary paths.
     * Output must be a new private staging directory. The caller commits only after success.
     */
    static void stage(File zip, File output, Map<String, Spec> required) throws IOException {
        verifyArchive(zip);
        stageVerified(zip, output, required);
    }
    static void stageVerified(File zip, File output, Map<String, Spec> required) throws IOException {
        if (required.isEmpty() || output.exists()) throw new IOException("New nonempty staging plan required");
        for (String path : required.keySet()) {
            if (!path.matches("patch/[A-Za-z0-9_-]+\\.bdd|audio/[A-Za-z0-9_. -]+\\.(ogg|wav)") ||
                path.contains("..")) throw new IOException("Invalid manifest path");
        }
        if (!output.mkdir()) throw new IOException("Cannot create staging directory");
        boolean success = false;
        try (ZipFile z = new ZipFile(zip)) {
            Map<String, ZipEntry> selected = new HashMap<>();
            Enumeration<? extends ZipEntry> entries = z.entries();
            while (entries.hasMoreElements()) {
                ZipEntry e = entries.nextElement();
                if (e.isDirectory()) continue;
                String name = e.getName();
                if (name.startsWith(ROOT)) name = name.substring(ROOT.length());
                if (name.startsWith("files/")) name = name.substring(6);
                if (!required.containsKey(name)) continue;
                if (selected.put(name, e) != null) throw new IOException("Duplicate resource: " + name);
            }
            if (!selected.keySet().equals(required.keySet()))
                throw new IOException("Release missing required resources: " + missing(required.keySet(), selected.keySet()));
            for (Map.Entry<String, Spec> e : required.entrySet()) {
                File dest = new File(output, e.getKey());
                if (!dest.getCanonicalPath().startsWith(output.getCanonicalPath() + File.separator))
                    throw new IOException("Unsafe destination");
                if (!dest.getParentFile().isDirectory() && !dest.getParentFile().mkdirs())
                    throw new IOException("Cannot create resource directory");
                try (InputStream in = z.getInputStream(selected.get(e.getKey()));
                     OutputStream out = new FileOutputStream(dest)) { checkedCopy(in, out, e.getValue()); }
            }
            success = true;
        } finally { if (!success) delete(output); }
    }
    static final long SUPPLEMENT_SIZE = 37215795L;
    static final String SUPPLEMENT_SHA = "73e7e37d016297fffb7908ca0b1cf79cc1643c4b1fbb6702ac2353a4e897b4cc";

    static void verifySupplement(File zip) throws IOException {
        try (InputStream in = new FileInputStream(zip)) {
            checkedCopy(in, null, new Spec(SUPPLEMENT_SIZE, SUPPLEMENT_SHA));
        }
    }

    /** Stage pinned base and supplemental resources without touching live game data.
     * Both files must be obtained through authorized access.
     */
    static void stageWithSupplement(File base, File supplement, File output,
                                    Map<String, Spec> required) throws IOException {
        verifyArchive(base);
        verifySupplement(supplement);
        stageSplitVerified(base, supplement, output, required);
    }

    static void stageSplitVerified(File base, File supplement, File output,
                                   Map<String, Spec> required) throws IOException {
        Map<String, Spec> patch = new HashMap<>(), audio = new HashMap<>();
        for (Map.Entry<String, Spec> e : required.entrySet()) {
            if (e.getKey().startsWith("patch/")) patch.put(e.getKey(), e.getValue());
            else if (e.getKey().startsWith("audio/")) audio.put(e.getKey(), e.getValue());
            else throw new IOException("Unexpected resource path");
        }
        if (patch.isEmpty() || audio.isEmpty() || output.exists() || !output.mkdir())
            throw new IOException("New staging directory and both resource sets required");
        boolean success = false;
        try {
            File b = new File(output, ".base"), a = new File(output, ".supplement");
            stageVerified(base, b, patch);
            stageVerified(supplement, a, audio);
            if (!new File(b, "patch").renameTo(new File(output, "patch")) ||
                !new File(a, "audio").renameTo(new File(output, "audio")))
                throw new IOException("Cannot merge staged resources");
            if (!b.delete() || !a.delete()) throw new IOException("Cannot clean staging containers");
            success = true;
        } finally { if (!success) delete(output); }
    }

    private static Set<String> missing(Set<String> need, Set<String> have) {
        Set<String> result = new TreeSet<>(need); result.removeAll(have); return result;
    }
    private static void delete(File f) {
        File[] children = f.listFiles();
        if (children != null) for (File child : children) delete(child);
        f.delete();
    }
}
