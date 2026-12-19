using UnrealBuildTool;

public class TianyiEditorTarget : TargetRules
{
    public TianyiEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.Latest;
        IncludeOrderVersion = EngineIncludeOrderVersion.Latest;
        ExtraModuleNames.Add("Tianyi");
    }
}
