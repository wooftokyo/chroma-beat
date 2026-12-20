extends Node

# === AdMob Manager (Poing Studios v4 High-Level API) ===

const REWARDED_ID_IOS: String = ""
const REWARDED_ID_ANDROID: String = ""
const TEST_REWARDED_IOS: String = ""
const TEST_REWARDED_ANDROID: String = ""
const USE_TEST_ADS: bool = false

var _plugin_available: bool = false
var _rewarded_ad: RewardedAd = null
var _rewarded_loaded: bool = false
var _reward_callback: Callable = Callable()
var _reward_earned: bool = false
var _use_test_fallback: bool = false
var _load_fail_count: int = 0

signal ad_reward_granted
signal ad_failed

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _is_plugin_available():
		_plugin_available = true
		if OS.get_name() == "iOS":
			# Wait for native ATT dialog to be shown and responded to
			get_tree().create_timer(3.0).timeout.connect(_request_consent)
		else:
			_request_consent()
	else:
		push_warning("[AdMob] Plugin not available")

func _request_consent() -> void:
	# UMP同意フロー（iOS ATT対応）
	var params := ConsentRequestParameters.new()
	params.tag_for_under_age_of_consent = false
	UserMessagingPlatform.consent_information.update(
		params, _on_consent_updated, _on_consent_update_failed)

func _on_consent_updated() -> void:
	print("[AdMob] Consent info updated, status=", UserMessagingPlatform.consent_information.get_consent_status())
	if UserMessagingPlatform.consent_information.get_is_consent_form_available():
		UserMessagingPlatform.load_consent_form(_on_consent_form_loaded, _on_consent_form_load_failed)
	else:
		_init_ads()

func _on_consent_update_failed(error: FormError) -> void:
	print("[AdMob] Consent update failed: ", error.message if error else "unknown")
	_init_ads()

func _on_consent_form_loaded(consent_form: ConsentForm) -> void:
	consent_form.show(_on_consent_form_dismissed)

func _on_consent_form_load_failed(_error: FormError) -> void:
	print("[AdMob] Failed to load consent form")
	_init_ads()

func _on_consent_form_dismissed(_error: FormError) -> void:
	print("[AdMob] Consent form dismissed")
	_init_ads()

func _init_ads() -> void:
	MobileAds.initialize()
	_load_rewarded()

func _is_plugin_available() -> bool:
	# Check if the Android/iOS AdMob singleton is registered
	if OS.get_name() == "Android":
		return Engine.has_singleton("PoingGodotAdMobRewardedAd")
	elif OS.get_name() == "iOS":
		return Engine.has_singleton("PoingGodotAdMobRewardedAd")
	return false

func _get_ad_unit_id() -> String:
	var use_test: bool = USE_TEST_ADS or _use_test_fallback
	if OS.get_name() == "Android":
		return TEST_REWARDED_ANDROID if use_test else REWARDED_ID_ANDROID
	else:
		return TEST_REWARDED_IOS if use_test else REWARDED_ID_IOS

func _load_rewarded() -> void:
	_rewarded_loaded = false
	var ad_id: String = _get_ad_unit_id()
	print("[AdMob] Loading ad: ", ad_id)

	var callback := RewardedAdLoadCallback.new()
	callback.on_ad_loaded = func(rewarded_ad: RewardedAd) -> void:
		print("[AdMob] Ad loaded successfully!")
		_rewarded_ad = rewarded_ad
		_rewarded_loaded = true
		_load_fail_count = 0
		# フルスクリーンコールバック設定
		var fs_callback := FullScreenContentCallback.new()
		fs_callback.on_ad_dismissed_full_screen_content = func() -> void:
			print("[AdMob] Ad dismissed, reward_earned=", _reward_earned)
			# 報酬コールバックを広告が完全に閉じてから実行
			if _reward_earned and _reward_callback.is_valid():
				_reward_callback.call()
			_reward_callback = Callable()
			_reward_earned = false
			get_tree().paused = false
			BgmManager.resume()
			_rewarded_loaded = false
			_rewarded_ad = null
			_load_rewarded()
		fs_callback.on_ad_failed_to_show_full_screen_content = func(_error: AdError) -> void:
			print("[AdMob] Ad failed to show")
			_reward_callback = Callable()
			get_tree().paused = false
			BgmManager.resume()
			_rewarded_loaded = false
			_rewarded_ad = null
			ad_failed.emit()
			_load_rewarded()
		_rewarded_ad.full_screen_content_callback = fs_callback

	callback.on_ad_failed_to_load = func(error: LoadAdError) -> void:
		print("[AdMob] Ad failed to load: ", error.message)
		_rewarded_loaded = false
		_load_fail_count += 1
		if not USE_TEST_ADS and not _use_test_fallback and _load_fail_count >= 3:
			print("[AdMob] Switching to test ads after 3 failures")
			_use_test_fallback = true
			_load_fail_count = 0
		get_tree().create_timer(5.0).timeout.connect(_load_rewarded)

	RewardedAdLoader.new().load(ad_id, AdRequest.new(), callback)

# === 公開API ===

func is_ad_ready() -> bool:
	return _plugin_available and _rewarded_loaded

func show_rewarded_ad(callback: Callable) -> void:
	BgmManager.pause()
	get_tree().paused = true
	_reward_callback = callback
	_reward_earned = false
	if _plugin_available and _rewarded_loaded and _rewarded_ad:
		print("[AdMob] Showing real ad")
		var reward_listener := OnUserEarnedRewardListener.new()
		reward_listener.on_user_earned_reward = func(_reward: RewardedItem) -> void:
			print("[AdMob] Reward earned!")
			_reward_earned = true
			ad_reward_granted.emit()
		_rewarded_ad.show(reward_listener)
	elif _plugin_available:
		print("[AdMob] Ad not loaded, loading now...")
		_load_rewarded()
		get_tree().paused = false
		BgmManager.resume()
		if callback.is_valid():
			callback.call()
		_reward_callback = Callable()
	else:
		# プラグインなし（PCエディタ等）— コールバック即実行（テスト用）
		print("[AdMob] Plugin not available, granting reward for testing")
		get_tree().paused = false
		BgmManager.resume()
		if callback.is_valid():
			callback.call()
		_reward_callback = Callable()
