using System;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using UnityEditor;
using UnityEngine;

namespace HkghAudit {
    public static class ModOnlyAudit {
        const string ExpectedBundle = "2c985642dd1b1c9c929c407b9933418a7bbbdfedde1727267ea21bfe63cd0e25";
        const string ExpectedLua = "ce5ac46096ee4671f76e201d2820e68d35bde73cc37be6b4415cbf561f4ddd03";
        [Serializable] class Report {
            public string editorVersion, inputSha256, luaSha256, status, phase, scope;
            public int textAssetCount;
        }
        static string Hash(byte[] bytes) {
            using (var h=SHA256.Create()) return BitConverter.ToString(h.ComputeHash(bytes)).Replace("-", "").ToLowerInvariant();
        }
        static void Require(bool ok, string reason) {
            if (!ok) throw new InvalidOperationException(reason);
        }
        public static void Run() {
            string root=Path.GetFullPath(Path.Combine(Application.dataPath,".."));
            string reportPath=Path.GetFullPath(Path.Combine(root,"..","unity-audit-output","mod01-report.json"));
            Directory.CreateDirectory(Path.GetDirectoryName(reportPath));
            var r=new Report {editorVersion=Application.unityVersion, status="FAIL", phase="input",
                scope="Independent Android-target Unity Editor load of exact plain mod only; not original game runtime"};
            AssetBundle bundle=null;
            try {
                Require(r.editorVersion.StartsWith("2022.3.62f1"), "Editor mismatch");
                Require(EditorUserBuildSettings.activeBuildTarget==BuildTarget.Android,"Target mismatch");
                string path=Path.Combine(root,"AuditInput","script.bdd");
                Require(File.Exists(path),"MOD01_MISSING");
                byte[] bytes=File.ReadAllBytes(path);
                r.inputSha256=Hash(bytes);
                Require(bytes.Length==1711538 && r.inputSha256==ExpectedBundle,"MOD01_WRONG_INPUT");
                Require(System.Text.Encoding.ASCII.GetString(bytes,32,7)=="UnityFS","MOD01_NOT_PLAIN_BDD");
                r.phase="unity_load";
                bundle=AssetBundle.LoadFromFile(path,0,32);
                Require(bundle!=null,"MOD01_UNITY_LOAD_FAILED");
                r.phase="textasset";
                var assets=bundle.LoadAllAssets<TextAsset>();
                r.textAssetCount=assets.Length;
                Require(assets.Length==243,"MOD01_TEXTASSET_COUNT_MISMATCH");
                var matches=assets.Where(a=>a.name=="ui_primary_uilogic.lua" || a.name=="ui_primary_uilogic").ToArray();
                Require(matches.Length==1,"MOD01_LUA_MISSING");
                r.luaSha256=Hash(matches[0].bytes);
                Require(r.luaSha256==ExpectedLua,"MOD01_LUA_MISMATCH");
                Require(matches[0].text.Contains("offerPoemContents") && matches[0].text.Contains("HIỆP KHÁCH GIANG HỒ"),"MOD01_MARKERS_MISSING");
                r.phase="complete";
                r.status="PASS";
            } finally {
                File.WriteAllText(reportPath,JsonUtility.ToJson(r,true)+"\n");
                Debug.Log("HKGH_MOD01_AUDIT "+JsonUtility.ToJson(r));
                // Keep loaded objects until the batch Editor shuts down normally.
            }
        }
    }
}
