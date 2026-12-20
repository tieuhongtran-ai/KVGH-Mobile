using System;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using UnityEditor;
using UnityEngine;

namespace HkghAudit
{
    public static class BundleAudit
    {
        [Serializable] class Result {
            public string unityVersion, target, smoke, androidExport, modBundle, modSha256, luaSha256, scope;
            public int textAssetCount;
        }
        const string ExpectedBundle = "2c985642dd1b1c9c929c407b9933418a7bbbdfedde1727267ea21bfe63cd0e25";
        const string ExpectedLua = "ce5ac46096ee4671f76e201d2820e68d35bde73cc37be6b4415cbf561f4ddd03";
        static string Hash(byte[] bytes) {
            using (var sha = SHA256.Create())
                return BitConverter.ToString(sha.ComputeHash(bytes)).Replace("-", "").ToLowerInvariant();
        }
        static void Require(bool condition, string message) {
            if (!condition) throw new InvalidOperationException(message);
        }
        public static void RunLinux() { Run(false); }
        public static void RunAndroid() { Run(true); }
        static void Run(bool isAndroid) {
            var root = Path.GetFullPath(Path.Combine(Application.dataPath, ".."));
            var output = Path.GetFullPath(Path.Combine(root, "..", "unity-audit-output"));
            Directory.CreateDirectory(output);
            var result = new Result {
                unityVersion = Application.unityVersion, target = isAndroid ? "Android" : "StandaloneLinux64",
                smoke = "NOT_RUN", androidExport = "NOT_RUN", modBundle = "NOT_PROVIDED",
                scope = "Independent Unity Editor test of plain AssetBundle only; no game runtime or protected resource changes"
            };
            try {
                Require(Application.unityVersion.StartsWith("2022.3.62f1"), "Unexpected editor version");
                const string asset = "Assets/HkghAuditFixture.txt";
                const string payload = "HKGH original synthetic test fixture";
                File.WriteAllText(Path.Combine(root, asset), payload);
                AssetDatabase.ImportAsset(asset, ImportAssetOptions.ForceSynchronousImport);
                var target = isAndroid ? BuildTarget.Android : BuildTarget.StandaloneLinux64;
                Require(EditorUserBuildSettings.activeBuildTarget == target,
                    "Editor active target mismatch: " + EditorUserBuildSettings.activeBuildTarget);
                var temp = Path.Combine(root, "Temp", "HkghBundleAudit", target.ToString());
                Directory.CreateDirectory(temp);
                var build = new AssetBundleBuild {
                    assetBundleName = "audit-fixture", assetNames = new[] {asset}
                };
                var manifest = BuildPipeline.BuildAssetBundles(temp, new[]{build},
                    BuildAssetBundleOptions.ForceRebuildAssetBundle | BuildAssetBundleOptions.ChunkBasedCompression, target);
                Require(manifest != null && manifest.GetAllAssetBundles().Contains("audit-fixture"),
                    "AssetBundle export manifest missing");
                var path = Path.Combine(temp,"audit-fixture");
                var exported = File.ReadAllBytes(path);
                Require(exported.Length > 8 && System.Text.Encoding.ASCII.GetString(exported,0,7) == "UnityFS",
                    "AssetBundle output invalid");
                if (isAndroid) {
                    result.androidExport = "PASS";
                } else {
                    var bundle = AssetBundle.LoadFromFile(path);
                    Require(bundle != null,"Linux synthetic bundle read failed");
                    try {
                        var text = bundle.LoadAsset<TextAsset>(asset);
                        Require(text != null && text.text == payload,"Synthetic roundtrip mismatch");
                    } finally {bundle.Unload(true);}
                    result.smoke = "PASS";
                }
                var mod = Path.Combine(root,"AuditInput","script.bdd");
                if (isAndroid && File.Exists(mod)) {
                    result.modBundle = "FAIL";
                    var bytes = File.ReadAllBytes(mod);
                    result.modSha256 = Hash(bytes);
                    Require(bytes.Length == 1711538 && result.modSha256 == ExpectedBundle,
                        "Wrong mod BDD; no fallback");
                    Require(System.Text.Encoding.ASCII.GetString(bytes,32,7)=="UnityFS","Expected plain UnityFS");
                    var bdd = AssetBundle.LoadFromFile(mod, 0, 32);
                    Require(bdd != null,"Unity rejected plain bundle");
                    try {
                        var assets = bdd.LoadAllAssets<TextAsset>();
                        result.textAssetCount = assets.Length;
                        var matches = assets.Where(a => a.name == "ui_primary_uilogic.lua" || a.name == "ui_primary_uilogic").ToArray();
                        Require(matches.Length == 1,"Expected one patched Lua TextAsset");
                        result.luaSha256 = Hash(matches[0].bytes);
                        Require(result.luaSha256 == ExpectedLua,"Patched Lua mismatch");
                        result.modBundle = "PASS";
                    } finally {bdd.Unload(true);}
                }
                Debug.Log("HKGH_AUDIT " + JsonUtility.ToJson(result));
            } finally {
                File.WriteAllText(Path.Combine(output,"report.json"),JsonUtility.ToJson(result,true)+"\n");
            }
        }
    }
}
