using System;

namespace DSPAAMod.Core
{
    // Dlaa retains the old serialized value for migration; new selections use Dlss.
    public enum AaTechnique { Original, Fxaa, Taa, Dlaa, Dlss, Fsr }

    public readonly struct AaSettings : IEquatable<AaSettings>
    {
        public readonly AaTechnique Technique;
        public readonly ModelSelection Model;
        public readonly ResolutionMode Resolution;
        public readonly float FsrSharpness;
        public bool Temporal => Technique == AaTechnique.Dlss || Technique == AaTechnique.Fsr;
        public AaSettings(AaTechnique technique, ModelSelection model, ResolutionMode resolution = ResolutionMode.Dlaa, float fsrSharpness = 0f,
            Action<string> diagnostic = null)
        {
            if (!Enum.IsDefined(typeof(AaTechnique), technique)) throw new ArgumentOutOfRangeException(nameof(technique));
            if (!Enum.IsDefined(typeof(ModelSelection), model))
            {
                if (technique == AaTechnique.Dlss || technique == AaTechnique.Dlaa) throw new ArgumentOutOfRangeException(nameof(model));
                diagnostic?.Invoke("Inactive DLSS model is invalid; the selected AA technique is unchanged.");
            }
            if (!Enum.IsDefined(typeof(ResolutionMode), resolution))
            {
                if (technique == AaTechnique.Dlss || technique == AaTechnique.Fsr) throw new ArgumentOutOfRangeException(nameof(resolution));
                diagnostic?.Invoke("Inactive resolution mode is invalid; the selected AA technique is unchanged.");
            }
            if (float.IsNaN(fsrSharpness) || float.IsInfinity(fsrSharpness) || fsrSharpness < 0f || fsrSharpness > 1f)
            {
                if (technique == AaTechnique.Fsr) throw new ArgumentOutOfRangeException(nameof(fsrSharpness));
                diagnostic?.Invoke("Inactive FSR sharpness is invalid; the selected AA technique is unchanged.");
            }
            FsrSharpness = fsrSharpness;
            // A legacy Dlaa config always meant native resolution, even if an unrelated
            // new resolution key was left behind by a later installation.
            Technique = technique == AaTechnique.Dlaa ? AaTechnique.Dlss : technique;
            Model = model;
            Resolution = technique == AaTechnique.Dlaa ? ResolutionMode.Dlaa : resolution;
        }
        // Installation never silently changes the game's current AA. Model selection
        // defaults to NVIDIA's recommended mapping once the user enables DLSS.
        public static AaSettings Default => new AaSettings(AaTechnique.Original, ModelSelection.Recommended);
        public bool Equals(AaSettings other) => Technique == other.Technique && Model == other.Model && Resolution == other.Resolution && FsrSharpness.Equals(other.FsrSharpness);
        public override bool Equals(object other) => other is AaSettings settings && Equals(settings);
        public override int GetHashCode() => ((((int)Technique * 397) ^ (int)Model) * 397 ^ (int)Resolution) * 397 ^ FsrSharpness.GetHashCode();
    }

    public sealed class SettingsSession
    {
        public AaSettings Applied { get; private set; }
        public AaSettings Draft { get; set; }
        public SettingsSession(AaSettings initial) { Applied = Draft = initial; }
        public void Open() { Draft = Applied; }
        public void Cancel() { Draft = Applied; }
        public void Defaults() { Draft = AaSettings.Default; }
        public void Apply() { Applied = Draft; }
    }
}
