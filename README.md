# Kernel source for Redmi Note 13 4G (sapphire) - msm-5.15 with full CLO history

GKI 5.15 / Android 13 kernel for the Xiaomi Redmi Note 13 4G (`sapphire`, SM6225 / bengal), with the full `msm-5.15` history.
Fork of [`The-Angel-Place-Sapphire/kernel_xiaomi_sapphire`](https://github.com/The-Angel-Place-Sapphire/kernel_xiaomi_sapphire).

> Recommended branch: [`Kernel-OSS`](../../tree/Kernel-OSS) - clean kernel, no root (no KernelSU, SuSFS or Baseband-guard).

![device](https://img.shields.io/badge/device-sapphire-6E56CF?style=flat-square)
![kernel](https://img.shields.io/badge/kernel-msm--5.15-00897B?style=flat-square)
![gki](https://img.shields.io/badge/GKI-5.15-orange?style=flat-square)
![root](https://img.shields.io/badge/root-no-red?style=flat-square)

<details>
<summary><b>Which branch to use?</b> (click to expand)</summary>

| Branch | Root | What it is |
|---|---|---|
| `Kernel-OSS` | No | Exact copy of `lineage-23.2` from [`saroj-nokia/kernel_xiaomi_sapphire`](https://github.com/saroj-nokia/kernel_xiaomi_sapphire) (commit `73712cd2`). No KernelSU, SuSFS or Baseband-guard. |
| `lineage-23.2` (default) | Yes | Kernel with `KernelSU-Next`, `SuSFS`, `Baseband-guard` and scheduler/Droidspaces tweaks. |
| `lineage-23.2-caf` | No | CAF base shared with the upstream repository. |

> `Kernel-OSS` is identical to the clean branch from saroj (compare: 0 commits and 0 files of difference). The `lineage-23.2` tree, in contrast, has **823 root-related entries**.

</details>

<details>
<summary><b>Important: the build still uses another branch</b></summary>

The manifest `WF-DT-Sapphire/local_manifests_sapphire@sapphire16` currently points to:

```xml
<project path="kernel/xiaomi/sapphire" name="kernel_xiaomi_sapphire"
         remote="WF-DT-Sapphire" revision="lineage-23.2" />
```

To build with the rootless kernel, change the `revision` to `Kernel-OSS` (the same applies to `kernel_xiaomi_sapphire-devicetrees` and `kernel_xiaomi_sapphire-modules` if they follow the same branch). **Nothing was changed in the manifest** - the current build still uses `lineage-23.2`.

</details>

<details>
<summary><b>Build</b></summary>

| Item | Value |
|---|---|
| Source | `kernel/xiaomi/sapphire` |
| Defconfig | `vendor/sapphire_defconfig` (`arch/arm64/configs/vendor/sapphire_defconfig`) |
| Architecture | `arm64` |
| Version | `5.15` (GKI, `LOCALVERSION="-android13-8"`) |
| Toolchain | Clang `r547379` |
| External modules | `kernel/xiaomi/sapphire-modules` (`securemsm-kernel`, `graphics-kernel`, `camera-kernel`, `audio-kernel`, `bt-kernel`) |
| Integration | `TARGET_KERNEL_SOURCE` and `INLINE_KERNEL_BUILDING := true` in the device tree `BoardConfig.mk` |

There is no standalone build script: the kernel is built by the LineageOS build together with the ROM (`m` / `brunch sapphire`).

</details>

<details>
<summary><b>What changes compared with lineage-23.2</b></summary>

`Kernel-OSS` does **not** contain the following, which are present in `lineage-23.2`:

- `KernelSU-Next/`
- `SuSFS`
- `Baseband-guard`
- commits `3e59a76` (adds KernelSU-Next, SuSFS and Baseband-guard) and `6aa7786` (UAPI 5/6 manager support)

It also does not include the other commits specific to the WF fork (SSG scheduler, Droidspaces, memory/suspend tweaks, etc.). If you only want to drop root and keep everything else, revert those two commits on top of `lineage-23.2` instead of copying saroj's branch.

</details>

<details>
<summary><b>Local usage</b></summary>

```bash
git clone https://github.com/WF-DT-Sapphire/kernel_xiaomi_sapphire.git kernel/xiaomi/sapphire
git -C kernel/xiaomi/sapphire checkout Kernel-OSS
```

Or, in the ROM manifest, change only the kernel project `revision` to `Kernel-OSS` and sync again.

</details>

<details>
<summary><b>Original AOSP documentation (patch rules)</b></summary>

# How do I submit patches to Android Common Kernels

1. BEST: Make all of your changes to upstream Linux. If appropriate, backport to the stable releases.
   These patches will be merged automatically in the corresponding common kernels. If the patch is already
   in upstream Linux, post a backport of the patch that conforms to the patch requirements below.
   - Do not send patches upstream that contain only symbol exports. To be considered for upstream Linux,
additions of `EXPORT_SYMBOL_GPL()` require an in-tree modular driver that uses the symbol -- so include
the new driver or changes to an existing driver in the same patchset as the export.
   - When sending patches upstream, the commit message must contain a clear case for why the patch
is needed and beneficial to the community. Enabling out-of-tree drivers or functionality is not
not a persuasive case.

2. LESS GOOD: Develop your patches out-of-tree (from an upstream Linux point-of-view). Unless these are
   fixing an Android-specific bug, these are very unlikely to be accepted unless they have been
   coordinated with kernel-team@android.com. If you want to proceed, post a patch that conforms to the
   patch requirements below.

# Common Kernel patch requirements

- All patches must conform to the Linux kernel coding standards and pass `scripts/checkpatch.pl`
- Patches shall not break gki_defconfig or allmodconfig builds for arm, arm64, x86, x86_64 architectures
(see  https://source.android.com/setup/build/building-kernels)
- If the patch is not merged from an upstream branch, the subject must be tagged with the type of patch:
`UPSTREAM:`, `BACKPORT:`, `FROMGIT:`, `FROMLIST:`, or `ANDROID:`.
- All patches must have a `Change-Id:` tag (see https://gerrit-review.googlesource.com/Documentation/user-changeid.html)
- If an Android bug has been assigned, there must be a `Bug:` tag.
- All patches must have a `Signed-off-by:` tag by the author and the submitter

Additional requirements are listed below based on patch type

## Requirements for backports from mainline Linux: `UPSTREAM:`, `BACKPORT:`

- If the patch is a cherry-pick from Linux mainline with no changes at all
    - tag the patch subject with `UPSTREAM:`.
    - add upstream commit information with a `(cherry picked from commit ...)` line
    - Example:
        - if the upstream commit message is
```
        important patch from upstream

        This is the detailed description of the important patch

        Signed-off-by: Fred Jones <fred.jones@foo.org>
```
>- then Joe Smith would upload the patch for the common kernel as
```
        UPSTREAM: important patch from upstream

        This is the detailed description of the important patch

        Signed-off-by: Fred Jones <fred.jones@foo.org>

        Bug: 135791357
        Change-Id: I4caaaa566ea080fa148c5e768bb1a0b6f7201c01
        (cherry picked from commit c31e73121f4c1ec41143423ac6ce3ce6dafdcec1)
        Signed-off-by: Joe Smith <joe.smith@foo.org>
```

- If the patch requires any changes from the upstream version, tag the patch with `BACKPORT:`
instead of `UPSTREAM:`.
    - use the same tags as `UPSTREAM:`
    - add comments about the changes under the `(cherry picked from commit ...)` line
    - Example:
```
        BACKPORT: important patch from upstream

        This is the detailed description of the important patch

        Signed-off-by: Fred Jones <fred.jones@foo.org>

        Bug: 135791357
        Change-Id: I4caaaa566ea080fa148c5e768bb1a0b6f7201c01
        (cherry picked from commit c31e73121f4c1ec41143423ac6ce3ce6dafdcec1)
        [joe: Resolved minor conflict in drivers/foo/bar.c ]
        Signed-off-by: Joe Smith <joe.smith@foo.org>
```

## Requirements for other backports: `FROMGIT:`, `FROMLIST:`,

- If the patch has been merged into an upstream maintainer tree, but has not yet
been merged into Linux mainline
    - tag the patch subject with `FROMGIT:`
    - add info on where the patch came from as `(cherry picked from commit <sha1> <repo> <branch>)`. This
must be a stable maintainer branch (not rebased, so don't use `linux-next` for example).
    - if changes were required, use `BACKPORT: FROMGIT:`
    - Example:
        - if the commit message in the maintainer tree is
```
        important patch from upstream

        This is the detailed description of the important patch

        Signed-off-by: Fred Jones <fred.jones@foo.org>
```
>- then Joe Smith would upload the patch for the common kernel as
```
        FROMGIT: important patch from upstream

        This is the detailed description of the important patch

        Signed-off-by: Fred Jones <fred.jones@foo.org>

        Bug: 135791357
        (cherry picked from commit 878a2fd9de10b03d11d2f622250285c7e63deace
         https://git.kernel.org/pub/scm/linux/kernel/git/foo/bar.git test-branch)
        Change-Id: I4caaaa566ea080fa148c5e768bb1a0b6f7201c01
        Signed-off-by: Joe Smith <joe.smith@foo.org>
```


- If the patch has been submitted to LKML, but not accepted into any maintainer tree
    - tag the patch subject with `FROMLIST:`
    - add a `Link:` tag with a link to the submittal on lore.kernel.org
    - add a `Bug:` tag with the Android bug (required for patches not accepted into
a maintainer tree)
    - if changes were required, use `BACKPORT: FROMLIST:`
    - Example:
```
        FROMLIST: important patch from upstream

        This is the detailed description of the important patch

        Signed-off-by: Fred Jones <fred.jones@foo.org>

        Bug: 135791357
        Link: https://lore.kernel.org/lkml/20190619171517.GA17557@someone.com/
        Change-Id: I4caaaa566ea080fa148c5e768bb1a0b6f7201c01
        Signed-off-by: Joe Smith <joe.smith@foo.org>
```

## Requirements for Android-specific patches: `ANDROID:`

- If the patch is fixing a bug to Android-specific code
    - tag the patch subject with `ANDROID:`
    - add a `Fixes:` tag that cites the patch with the bug
    - Example:
```
        ANDROID: fix android-specific bug in foobar.c

        This is the detailed description of the important fix

        Fixes: 1234abcd2468 ("foobar: add cool feature")
        Change-Id: I4caaaa566ea080fa148c5e768bb1a0b6f7201c01
        Signed-off-by: Joe Smith <joe.smith@foo.org>
```

- If the patch is a new feature
    - tag the patch subject with `ANDROID:`
    - add a `Bug:` tag with the Android bug (required for android-specific features)

</details>
