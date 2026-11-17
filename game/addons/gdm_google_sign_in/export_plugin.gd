@tool
extends EditorPlugin
## T-457: puts the native Google login bridge (bin/gdm-google-sign-in.aar, source in android_plugins/gdm_google_sign_in)
## and the Credential Manager libraries into the ANDROID export. Needs "Use Gradle Build" in the Android preset.
## Game side: scripts/account/client/google_native.gd. Rebuild the .aar: bash tools/build_google_signin_plugin.sh.

## Keep in sync with android_plugins/gdm_google_sign_in/build.gradle.
const DEPENDENCIES: PackedStringArray = [
	"androidx.credentials:credentials:1.5.0",
	"androidx.credentials:credentials-play-services-auth:1.5.0",
	"com.google.android.libraries.identity.googleid:googleid:1.1.1",
]
const AAR := "gdm_google_sign_in/bin/gdm-google-sign-in.aar"   # relative to res://addons/

var _export: GdmGoogleExport


func _enter_tree() -> void:
	_export = GdmGoogleExport.new()
	add_export_plugin(_export)


func _exit_tree() -> void:
	remove_export_plugin(_export)
	_export = null


class GdmGoogleExport extends EditorExportPlugin:
	func _get_name() -> String:
		return "GdmGoogleSignIn"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray([AAR])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return DEPENDENCIES
