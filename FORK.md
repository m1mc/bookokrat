# About this fork

A modified version of [bugzmanov/bookokrat](https://github.com/bugzmanov/bookokrat),
distributed under the same license (AGPL-3.0-or-later). Changes to upstream:

- MathML is rendered as Unicode math or as images through `mathra`.
- Kitty graphics and terminal detection work in more terminals and multiplexers.
- The Linux binaries load fontconfig on demand instead of requiring it at startup.

## Branches and releases

- `custom` (default) is the latest upstream release plus the changes above.
- Every week, `upstream-sync.yml` looks for a new upstream release tag, merges it into
  `custom`, tags it `vX.Y.Z-m1mc.1`, and publishes binaries for macOS and Linux.
- If that merge conflicts, the run fails and `custom` stays unchanged: merge the
  upstream tag by hand, push `custom`, and start the workflow again.
- To release changes made here, push the next tag, for example `v0.3.14-m1mc.2`.
