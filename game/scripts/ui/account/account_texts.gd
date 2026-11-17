class_name AccountTexts
extends RefCounted
## T-456: player-facing text of the account error codes (SupabaseAuth / GoogleLogin / NameRules), from data/i18n.

const KNOWN: Array[String] = ["no_config", "offline", "already_linked", "cancelled", "timeout", "denied",
		"browser_failed", "no_port", "native_unavailable", "unavailable", "linking_disabled", "rate_limited", "captcha",
		"busy", "refresh_dead", "anonymous_disabled"]


static func error(code: String) -> String:
	if code in KNOWN:
		return Tr.t("account.err." + code)
	return Tr.t("account.err.generic", [code])


## "" = name ok; else the sentence that explains what to fix.
static func name_problem(name: String) -> String:
	var why: String = NameRules.check(name)
	return "" if why == "" else Tr.t("account.name_why." + why)


static func status(kind: String) -> String:
	return Tr.t("account.status." + kind)
