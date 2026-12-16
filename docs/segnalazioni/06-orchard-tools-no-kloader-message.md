**Repo:** OrchardLinux/tools · **Label:** bug (small, UX)

**Title:** `install --no-kloader` on a device in iOS says "needs iPadOS ." (empty version list)

**Steps.** P107 (iPad mini 1) in iOS 9.3.6 with a jailbreak, CLI 0.4.19 and
0.4.20: `orchard install omarchy-a --disk --no-kloader`.

**Got:**

```
✕ This iPadOS version isn't supported yet
  Making room on this iPad needs iPadOS .
```

**Why** (`crates/flow/src/rules.rs`, `crates/cli/src/commands/install.rs`
@ ae22a37): with `--no-kloader`, `kdfu_from_ios` is false, so the flow looks
for a helper; the P107 has none, so it returns `Next::VersionUnsupported`.
The message then joins `device.routes.access[].versions`, which is empty for
the P107, hence "iPadOS ." Without `--no-kloader` the same command works:
the CLI runs kloader over SSH and installs.

**Related:** the same "needs iPadOS ." line appeared on a P105 in
orchard#769 (closed as a duplicate of #510), where it came from the missing
32-bit build and was called confusing; it is still printed in 0.4.20, here
for a different reason. Searched OrchardLinux/* on 16/12/2026: no issue
tracks the message itself.

**Suggestion:** when kloader would work but `--no-kloader` was given, say so
("this iPad enters kDFU with kloader over SSH; run without --no-kloader, or
put it in kDFU yourself"), and never print an empty version list.
