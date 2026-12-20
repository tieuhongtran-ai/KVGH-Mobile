using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace HkghAudit
{
    public static class LinuxPlayerAudit
    {
        static void Require(bool ok, string reason) {
            if (!ok) throw new InvalidOperationException(reason);
        }
        public static void Build()
        {
            Require(Application.unityVersion.StartsWith("2022.3.62f1"), "Wrong Unity version");
            Require(EditorUserBuildSettings.activeBuildTarget == BuildTarget.StandaloneLinux64, "Wrong active target");
            var root = Path.GetFullPath(Path.Combine(Application.dataPath, ".."));
            var output = Path.GetFullPath(Path.Combine(root, "..", "unity-audit-output", "StandaloneLinux64"));
            var bundleDir = Path.Combine(output, "fixture");
            Directory.CreateDirectory(bundleDir);
            const string asset = "Assets/HkghAuditFixture.txt";
            File.WriteAllText(Path.Combine(root, asset), "HKGH original synthetic test fixture");
            AssetDatabase.ImportAsset(asset, ImportAssetOptions.ForceSynchronousImport);
            var manifest = BuildPipeline.BuildAssetBundles(bundleDir, new[] {
                new AssetBundleBuild { assetBundleName = "audit-fixture", assetNames = new[] { asset } }
            }, BuildAssetBundleOptions.ForceRebuildAssetBundle | BuildAssetBundleOptions.ChunkBasedCompression,
                BuildTarget.StandaloneLinux64);
            Require(manifest != null && manifest.GetAllAssetBundles().Contains("audit-fixture"), "Bundle export failed");
            var fixture = Path.Combine(bundleDir, "audit-fixture");
            Require(File.Exists(fixture) && new FileInfo(fixture).Length > 8, "Bundle missing");
            Require(BuildPipeline.GetCRCForAssetBundle(fixture, out uint crc), "Bundle CRC unreadable");
            Debug.Log("HKGH_FIXTURE_EXPORTED crc=" + crc);
            const string scene = "Assets/HkghAuditScene.unity";
            var opened = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            Require(EditorSceneManager.SaveScene(opened, scene), "Scene save failed");
            PlayerSettings.SetScriptingBackend(BuildTargetGroup.Standalone, ScriptingImplementation.IL2CPP);
            var player = BuildPipeline.BuildPlayer(new BuildPlayerOptions {
                scenes = new[] { scene },
                locationPathName = Path.Combine(output,"Probe.x86_64"),
                target = BuildTarget.StandaloneLinux64,
                options = BuildOptions.None
            });
            Require(player.summary.result == BuildResult.Succeeded, "Linux test player build failed");
            Debug.Log("HKGH_PLAYER_BUILD_PASS");
        }
    }
}
