package com.chipop.kiemvongoffline;

import java.io.*;
import java.security.*;
import java.util.*;
import java.util.zip.*;

/** Imports authorized, verified release archives into the original installer's staging area.
 * Does not commit a chain, change its manifest, or write to live assets/saves.
 */
final class ChainReleaseImport {
    static final class Resource {
        final String path, sha;
        final long size;
        Resource(String path, long size, String sha) {
            if (path == null || !path.matches("patch/[A-Za-z0-9_-]+\\.bdd|audio/[A-Za-z0-9_. -]+\\.(ogg|wav)") ||
                path.contains("..") || size <= 0 || sha == null || !sha.matches("[0-9a-f]{64}"))
                throw new IllegalArgumentException("Unexpected resource");
            this.path = path; this.size = size; this.sha = sha;
        }
    }
    private static String hex(byte[] bytes) {
        StringBuilder b = new StringBuilder();
        for (byte x : bytes) b.append(String.format(Locale.ROOT, "%02x", x & 255));
        return b.toString();
    }
    private static MessageDigest digest() {
        try { return MessageDigest.getInstance("SHA-256"); }
        catch (NoSuchAlgorithmException e) { throw new AssertionError(e); }
    }
    private static boolean matches(File file, Resource r) throws IOException {
        if (!file.isFile() || file.length() != r.size) return false;
        MessageDigest d = digest();
        try (InputStream in = new FileInputStream(file)) {
            byte[] b = new byte[131072];
            for (int n; (n = in.read(b)) != -1;) d.update(b, 0, n);
        }
        return r.sha.equals(hex(d.digest()));
    }
    static int stageAuthorized(File base, File supplement, File external, File internal,
                               Collection<Resource> resources) throws IOException {
        ReleaseZipSource.verifyArchive(base);
        ReleaseZipSource.verifySupplement(supplement);
        return stageVerified(base, supplement, external, internal, resources);
    }
    /** Only for archives already verified by the caller (and isolated tests). */
    static int stageVerified(File base, File supplement, File external, File internal,
                             Collection<Resource> resources) throws IOException {
        if (!external.isDirectory() || !internal.isDirectory()) throw new IOException("Staging roots missing");
        Map<String,Resource> wanted = new TreeMap<>();
        for (Resource r : resources)
            if (wanted.put(r.path, r) != null) throw new IOException("Duplicate manifest resource");
        try (ZipFile b = new ZipFile(base); ZipFile a = new ZipFile(supplement)) {
            Map<String,ZipEntry> bp = index(b, wanted, "patch/");
            Map<String,ZipEntry> ap = index(a, wanted, "audio/");
            int count = 0;
            for (Resource r : wanted.values()) {
                boolean patch = r.path.startsWith("patch/");
                ZipEntry entry = (patch ? bp : ap).get(r.path);
                if (entry == null || entry.getSize() != r.size)
                    throw new IOException("Missing or incorrect resource size: " + r.path);
                File root = patch ? external : internal;
                File dest = new File(root, r.path + "." + r.sha.substring(0, 16));
                if (!dest.getCanonicalPath().startsWith(root.getCanonicalPath() + File.separator))
                    throw new IOException("Invalid staging path");
                if (matches(dest, r)) { count++; continue; }
                if (dest.exists()) throw new IOException("Existing invalid staging file; use original repair flow");
                if (!dest.getParentFile().isDirectory() && !dest.getParentFile().mkdirs())
                    throw new IOException("Cannot create staging directory");
                File tmp = File.createTempFile("verified-", ".part", dest.getParentFile());
                try {
                    MessageDigest d = digest();
                    long size = 0;
                    try (InputStream in = (patch ? b : a).getInputStream(entry);
                         FileOutputStream out = new FileOutputStream(tmp)) {
                        byte[] buf = new byte[131072];
                        for (int n; (n = in.read(buf)) != -1;) {
                            size += n;
                            if (size > r.size) throw new IOException("Resource exceeds manifest size");
                            out.write(buf, 0, n); d.update(buf, 0, n);
                        }
                        out.getFD().sync();
                    }
                    if (size != r.size || !r.sha.equals(hex(d.digest())))
                        throw new IOException("Resource digest mismatch: " + r.path);
                    if (dest.exists() || !tmp.renameTo(dest)) throw new IOException("Cannot stage resource");
                    count++;
                } finally { tmp.delete(); }
            }
            return count;
        }
    }
    private static Map<String,ZipEntry> index(ZipFile zip, Map<String,Resource> wanted, String prefix)
            throws IOException {
        Map<String,ZipEntry> map = new HashMap<>();
        Enumeration<? extends ZipEntry> entries = zip.entries();
        while (entries.hasMoreElements()) {
            ZipEntry entry = entries.nextElement();
            if (entry.isDirectory()) continue;
            String name = entry.getName();
            if (name.startsWith(ReleaseZipSource.ROOT)) name = name.substring(ReleaseZipSource.ROOT.length());
            if (name.startsWith("files/")) name = name.substring(6);
            if (!name.startsWith(prefix) || !wanted.containsKey(name)) continue;
            if (map.put(name, entry) != null) throw new IOException("Duplicate resource: " + name);
        }
        return map;
    }
}
