using System;
using System.IO;
using System.Collections;
using UnityEngine;

namespace HkghAudit
{
    public sealed class BundleRuntimeProbe : MonoBehaviour
    {
        private AssetBundle bundle;
        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void StartProbe()
        {
            var args = Environment.GetCommandLineArgs();
            int index = Array.IndexOf(args, "-hkghFixture");
            if (index < 0) return;
            var host = new GameObject("HKGH runtime probe");
            host.AddComponent<BundleRuntimeProbe>().StartCoroutine(
                host.GetComponent<BundleRuntimeProbe>().Run(args, index));
        }
        IEnumerator Run(string[] args, int index)
        {
            // Let scene initialization finish before loading or quitting.
            yield return null;
            int code = 1;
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
            // Keep the loaded bundle alive until Unity's normal shutdown.
            // Do not force Unload(true) or Quit inside AfterSceneLoad initialization.
            yield return null;
            yield return null;
            Debug.Log("HKGH_PLAYER_REQUEST_QUIT code=" + code);
            Application.Quit(code);
        }
    }
}
