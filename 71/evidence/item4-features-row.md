# Item 4 — project.godot features row via the gdmcp route
date: 2026-12-11T00:50:16Z UTC; branch: feature/71-godot-4.8-upgrade @ 3ce5029

authoring route (mandatory per plan Item 4 / spec R-3+SC-4): gdmcp tool-call execute_editor_script --apply --allow-open-world over the live 4.8 editor (PULSE_SINK-routed Xvfb session; audio-route verification recorded at evidence/audio-route-verification.txt)

tool receipts (the executing batch, non-empty output per the #46 ruling):
  ["step1","step2 <null>","step3 [\"4.8\"]","step4","step5 err=0","step6 [\"4.8\"]"] — success: true
  step5 err=0 = ProjectSettings.save() succeeded; step6 readback = ["4.8"]

disk state: mukunum-akisuwok-mayuk/project.godot:17 config/features=PackedStringArray("4.8")

engine console after the batch: get_editor_logs non-Info rows = the session's own diagnose/probe compile+permission failures (indices 377-396), no runtime errors from the successful batch

regeneration-rule disposition: the 4.8 boot's own project.godot re-save (the row churn the research card predicted) occurred before the authored edit; its file content is byte-identical row-value-wise to the gdmcp-authored state — subsumed by the authored result; engine-regenerated sidecars: none produced beyond project.godot (git status witnessed).
