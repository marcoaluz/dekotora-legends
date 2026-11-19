extends TestCase
## T-464: phone vibration: option on/off, minimum length, amplitude by impact, rate limit, scrape ignored.

func _feel() -> TruckFeel:
	return TruckFeel.new()


func test_option_off_never_fires() -> void:
	Haptics.reset_limiter()
	var before: int = Haptics.fired_count
	check(not Haptics._fire(120.0, false, _feel(), 1000), "option off: does not fire")
	check_eq(Haptics.fired_count, before, "option off: counter unchanged")
	check_eq(Haptics.last_ms, 0, "option off: 0 ms")


func test_option_on_fires_and_raises_short_pulses() -> void:
	Haptics.reset_limiter()
	var before: int = Haptics.fired_count
	check(Haptics._fire(14.0, true, _feel(), 1000), "option on: fires")
	check_eq(Haptics.fired_count, before + 1, "option on: counter +1")
	check(Haptics.last_ms >= Haptics.MIN_MS, "short pulse raised to the minimum (%d ms)" % Haptics.last_ms)


func test_rate_limit_150ms() -> void:
	Haptics.reset_limiter()
	check(Haptics._fire(80.0, true, _feel(), 5000), "first fires")
	check(not Haptics._fire(80.0, true, _feel(), 5100), "100 ms later: blocked")
	check(Haptics._fire(80.0, true, _feel(), 5160), "160 ms later: fires")


func test_amplitude_grows_with_impact() -> void:
	var f: TruckFeel = _feel()
	var weak: float = Haptics.amplitude(Haptics.impact_ms(1.5), f)
	var strong: float = Haptics.amplitude(Haptics.impact_ms(8.0), f)
	check(strong > weak, "hard hit has more amplitude (%.2f > %.2f)" % [strong, weak])
	check(Haptics.impact_ms(8.0) > Haptics.impact_ms(1.5), "hard hit is longer")
	check(strong <= 1.0 and weak >= 0.0, "amplitude within 0..1")


func test_scrape_is_ignored() -> void:
	Haptics.reset_limiter()
	var before: int = Haptics.fired_count
	check(not Haptics._fire(Haptics.impact_ms(0.5), true, _feel(), 9000), "scrape: no vibration")
	check_eq(Haptics.fired_count, before, "scrape: counter unchanged")
