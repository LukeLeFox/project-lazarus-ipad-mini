**Repo:** OrchardLinux/orchard · **Label:** bug

**Title:** kernel/upstream-armv7.lock (07247fc) has no s5l8942x-p107 DTB: `kernel/build p107` fails

`sources/orchard/kernel/build p107` at the locked kernel 07247fca fails with
"Missing DTB s5l8942x-p107": the P107 device tree arrived later (linux#436,
a2d3000), and the P107.mtprops fix in linux#484. Building with
`--kernel-tree` on OrchardLinux/linux armv7 @ 13a607f works and boots on
hardware. Suggest bumping the lock past linux#484 so `kernel/build p107`
works out of the box.
