# Font provenance — bundled faces

Bundled under the SIL Open Font License 1.1; license texts ship alongside each
family in this directory. No runtime dependency on system-installed or
package-manager-acquired fonts (mukunum-akisuwok-mayuk#73 R-4). Upstream
release assets publish no SHA-256 digests; the digests below were computed
from the pinned upstream downloads at acquisition (2026-12-17).

| File | Face / version | Upstream origin | SHA-256 |
|---|---|---|---|
| `ShantellSans-Normal-Medium.otf` | Shantell Sans 1.011 — Normal Medium static instance | `https://github.com/arrowtype/shantell-sans/releases/download/1.011/Shantell_Sans_1.011.zip` (release tag `1.011`, commit `68f5eca`) | `97faf292b154159d61a321e48116fd05844c65b5433f6a3c05690c9fe966456b` |
| `OFL-ShantellSans-1.011.txt` | Shantell Sans OFL-1.1 license text | same release | `ebfce7d104d597c385b71e9fbf8f0e2034e73320f857086105dc265b82c05caa` |
| `Andika-Medium.ttf` | SIL Andika 7.000 — Medium | SIL International, Andika 7.000 release (zip SHA-256 `88ba6ea41ef4a8e5214b090df8fa2983be1babe4843efaa99cdb6078b0e2c070`) | `dccaf8662b5883ff9c3a2a9290ba1793bf93d8237a03e65b22c2eef1a626e164` |
| `OFL-Andika-7.000.txt` | Andika OFL-1.1 license text | same release | `fd0f044f061aa463fa1675a71fa0c229a067e2062c321c89e5f20965883f23b2` |
| `cherokee_handone.ttf` | CherokeeHandone (existing, carried from the 3.x donor project, issue #11) | pre-existing in-repo | n/a — pre-existing content, untouched by #73 |

Notes:

- The Shantell Sans instance is `Normal Medium` (Bounce 0 / Informality 0,
  weight class 500), matching the existing CherokeeHandone Medium weight
  class per the #73 plan deferral; the upstream 1.011 release note records
  the static set's improved style-mapping name data.
- Andika 7.000 acquired live 2026-12-17 during the #73 research cycle
  (zip digest above); the research card `.issues/research-cards/font-costipa-candidates-20261217.yaml`
  records the cmap-level verification of the same acquisition.
