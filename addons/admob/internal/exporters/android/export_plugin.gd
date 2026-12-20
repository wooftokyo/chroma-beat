extends EditorExportPlugin

const Config = null

func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid

func _get_name() -> String:
	return "PoingAdMobAndroid"

func _get_android_libraries(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
	var variant := "debug" if debug else "release"
	var libs: PackedStringArray = []

	# Core ads plugin (always include)
	var ads_base := "res://addons/admob/android/bin/ads/libs"
	libs.append("%s/poing-godot-admob-ads-%s.aar" % [ads_base, variant])
	libs.append("%s/poing-godot-admob-core-%s.aar" % [ads_base, variant])

	# Optional mediation adapters
	var adapters := ["adcolony", "meta", "vungle"]
	for adapter in adapters:
		var adapter_path := "res://addons/admob/android/bin/%s/libs/poing-godot-admob-%s-%s.aar" % [adapter, adapter, variant]
		if FileAccess.file_exists(adapter_path):
			libs.append(adapter_path)

	return libs

func _get_android_dependencies(platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
	return PackedStringArray(["com.google.android.gms:play-services-ads:24.9.0"])
