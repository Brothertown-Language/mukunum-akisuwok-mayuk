# The #73 app-typeface coverage fixture — Shantell Sans primary + Andika
# companion chain (mukunum-akisuwok-mayuk#73 SC-3, SC-4).
#
# Asserts purely against the bundled faces (never OS-substitution output):
#   (1) every literal Costa member of the R-3 set has a glyph in the PRIMARY
#       Shantell face (has_char);
#   (2) every transcription-set member (IPA extensions + stress/length
#       modifiers + combining marks) resolves through the primary+fallbacks
#       chain — and, factually, through Andika (the companion's role);
#   (3) the three decomposed sequences (base + U+0301/U+0302/U+030C) shape
#       without notdef (TextServer, glyph index != 0) and every shaped glyph's
#       font_rid is one of the bundled chain's rids;
#   (4) the on-record SNEA strings render glyph-complete (zero notdef) under
#       the theme font chain at each of the eight #49 role sizes.
# Tier: smoke (default always-run, seconds-scale; in-memory shaping only).
extends GdUnitTestSuite

const COSTA_PRIMARY := [
	0x0061, 0x0069, 0x006F, 0x0075, 0x0063, 0x0068, 0x006B, 0x006D, 0x006E,
	0x0070, 0x0071, 0x0073, 0x0074, 0x0077, 0x0079, # a i o u c h k m n p q s t w y
	0x00E1, 0x00F4, 0x00E2, 0x0161, 0x010D, 0x2019, 0x0027, 0x002D, # á ô â š č ’ ' -
]

const TRANSCRIPTION := [
	0x0259, 0x025B, 0x02D0, 0x02C8, 0x02CC, 0x02B0, 0x02B7, 0x0301, 0x0302, 0x030C, 0x0330,
]

const TITLE := "Mukunumsh Akisuwôkansh Máyuk"
const SUBTITLE := "náyuwáyu tátupi kusawasu- kipunumuwôk"

# The #49 role vocabulary's sizes (role -> px).
const ROLE_SIZES := {
	# Sizes compensate Shantell's 1.53x line box so each control box matches
	# its pre-swap height (2026-12-17 box-restore amendment).
	# Box-restore + flow-variation vocabulary (2026-12-17): single-line roles
	# at box-parity sizes, header/flow roles at full pre-swap size on their
	# compressed line boxes (app_font_flow*).
	"Title": 96, "SlotButton": 42, "Prompt": 42, "Body": 48,
	"HudHeader": 64, "HudScore": 96, "HudOverlay": 96, "RichTextLabel": 64,
}


func test_costa_members_have_glyphs_in_primary_face() -> void:
	var primary: Font = load("res://fonts/ShantellSans-Normal-Medium.otf")
	assert_that(primary).is_not_null()
	var missing := []
	for cp in COSTA_PRIMARY:
		if not primary.has_char(cp):
			missing.append("U+%04X" % cp)
	assert_array(missing).is_empty()


func test_transcription_members_resolve_through_bundled_chain() -> void:
	var chain: Font = load("res://fonts/app_font.tres")
	var andika: Font = load("res://fonts/Andika-Medium.ttf")
	assert_that(chain).is_not_null()
	assert_that(andika).is_not_null()
	var chain_missing := []
	var andika_missing := []
	for cp in TRANSCRIPTION:
		if not chain.has_char(cp):
			chain_missing.append("U+%04X" % cp)
		if not andika.has_char(cp):
			andika_missing.append("U+%04X" % cp)
	# the chain resolves every member; the companion's factual coverage role:
	# Andika itself carries the transcription set.
	assert_array(chain_missing).is_empty()
	assert_array(andika_missing).is_empty()


func test_decomposed_sequences_shape_without_notdef_in_bundled_chain() -> void:
	var ts: TextServer = TextServerManager.get_primary_interface()
	var chain: Font = load("res://fonts/app_font.tres")
	var chain_rids = chain.get_rids()
	var sequences := {
		"a+0301": [0x0061, 0x0301],
		"o+0302": [0x006F, 0x0302],
		"c+030C": [0x0063, 0x030C],
		"a+030C": [0x0061, 0x030C],
		"s+030C": [0x0073, 0x030C],
	}
	var failures := []
	for name in sequences:
		var rid: RID = ts.create_shaped_text()
		var text := "".join(sequences[name].map(
			func(cp): return String.chr(cp)))
		ts.shaped_text_add_string(rid, text, chain_rids, 64)
		var count: int = ts.shaped_text_get_glyph_count(rid)
		var glyphs = ts.shaped_text_get_glyphs(rid)
		for i in count:
			var g: Dictionary = glyphs[i]
			if int(g["index"]) == 0:
				failures.append("%s glyph %d is notdef" % [name, i])
			if g["font_rid"] not in chain_rids:
				failures.append("%s glyph %d not resolved in bundled chain" % [name, i])
		ts.free_rid(rid)
	failures.sort()
	assert_array(failures).is_empty()


func test_snea_strings_render_zero_notdef_at_all_role_sizes() -> void:
	var ts: TextServer = TextServerManager.get_primary_interface()
	var chain: Font = load("res://fonts/app_font.tres")
	var chain_rids = chain.get_rids()
	var failures := []
	for role in ROLE_SIZES:
		var size: int = ROLE_SIZES[role]
		for text in [TITLE, SUBTITLE]:
			var rid: RID = ts.create_shaped_text()
			ts.shaped_text_add_string(rid, text, chain_rids, size)
			var count: int = ts.shaped_text_get_glyph_count(rid)
			var glyphs = ts.shaped_text_get_glyphs(rid)
			for i in count:
				var g: Dictionary = glyphs[i]
				if int(g["index"]) == 0:
					failures.append("%s '%s' glyph %d is notdef" % [role, text, i])
				if g["font_rid"] not in chain_rids:
					failures.append("%s '%s' glyph %d not resolved in bundled chain" % [role, text, i])
			ts.free_rid(rid)
	failures.sort()
	assert_array(failures).is_empty()
