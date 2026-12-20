using System;
using System.IO;
using UnityEngine;

namespace HkghAudit
{
    public static class BundleRuntimeProbe
    {
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void Run()
        {
            var args = Environment.GetCommandLineArgs();
            int index = Array.IndexOf(args, "-hkghFixture");
            if (index < 0) return;
            int code = 1;
            AssetBundle bundle = null;
            try
            {
                if (index + 1 >= args.Length) throw new ArgumentException("Fixture path missing");
                bundle = AssetBundle.LoadFromFile(Path.GetFullPath(args[index + 1]));
                if (bundle == null) throw new InvalidOperationException("Player could not load fixture");
                var text = bundle.LoadAsset<TextAsset>("Assets/HkghAuditFixture.txt");
                if (text == null || text.text != "HKGH original synthetic test fixture")
                    throw new InvalidOperationException("Fixture content mismatch");
                Debug.Log("HKGH_PLAYER_READ_PASS");
                code = 0;
            }
            catch (Exception ex)
            {
                Debug.LogError("HKGH_PLAYER_READ_FAIL: " + ex.GetType().Name + ": " + ex.Message);
            }
            finally
            {
                if (bundle != null) bundle.Unload(true);
                Application.Quit(code);
            }
        }
    }
}
