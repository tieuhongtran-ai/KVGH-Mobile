package com.chipop.kiemvongoffline;
final class ChainManifest {
 static final class Entry {
  final String path, sha256; final long size;
  Entry(String path,long size,String sha256){this.path=path;this.size=size;this.sha256=sha256;}
 }
}
