# Kernel source for Redmi Note 13 4G (sapphire) - msm-5.15 with full CLO history

Kernel **GKI 5.15 / Android 13** para o Xiaomi **Redmi Note 13 4G** (`sapphire`, SM6225 / bengal), com o histórico completo do `msm-5.15`.
Fork de [`The-Angel-Place-Sapphire/kernel_xiaomi_sapphire`](https://github.com/The-Angel-Place-Sapphire/kernel_xiaomi_sapphire).

> **Branch recomendada: [`Kernel-OSS`](../../tree/Kernel-OSS)** — kernel limpo, **sem root** (sem KernelSU / SuSFS / Baseband-guard).

![device](https://img.shields.io/badge/device-sapphire-6E56CF?style=flat-square)
![kernel](https://img.shields.io/badge/kernel-msm--5.15-00897B?style=flat-square)
![gki](https://img.shields.io/badge/GKI-5.15-orange?style=flat-square)
![root](https://img.shields.io/badge/root-no-red?style=flat-square)

<details>
<summary><b>🔀 Qual branch usar?</b> (clique para expandir)</summary>

| Branch | Root | O que é |
|---|---|---|
| `Kernel-OSS` | ❌ | Cópia exata da `lineage-23.2` do [`saroj-nokia/kernel_xiaomi_sapphire`](https://github.com/saroj-nokia/kernel_xiaomi_sapphire) (commit `73712cd2`). **Sem KernelSU/SuSFS/Baseband-guard.** |
| `lineage-23.2` (padrão) | ✅ | Kernel com `KernelSU-Next`, `SuSFS`, `Baseband-guard` e ajustes de scheduler/Droidspaces. |
| `lineage-23.2-caf` | ❌ | Base CAF compartilhada com o upstream. |

> A branch `Kernel-OSS` é idêntica à branch limpa do saroj (`compare`: 0 commits e 0 arquivos de diferença). A árvore da `lineage-23.2`, por outro lado, tem **823 entradas** relacionadas a root.

</details>

<details>
<summary><b>📌 Importante: o build ainda usa outra branch</b></summary>

O manifest `WF-DT-Sapphire/local_manifests_sapphire@sapphire16` aponta hoje para:

```xml
<project path="kernel/xiaomi/sapphire" name="kernel_xiaomi_sapphire"
         remote="WF-DT-Sapphire" revision="lineage-23.2" />
```

Para compilar com o kernel sem root, troque a `revision` para `Kernel-OSS` (também vale para `kernel_xiaomi_sapphire-devicetrees` e `kernel_xiaomi_sapphire-modules`, se esses acompanharem a mesma branch). **Nada foi alterado no manifest** — o build atual continua usando `lineage-23.2`.

</details>

<details>
<summary><b>🔧 Build</b></summary>

| Item | Valor |
|---|---|
| Fonte | `kernel/xiaomi/sapphire` |
| Defconfig | `vendor/sapphire_defconfig` (`arch/arm64/configs/vendor/sapphire_defconfig`) |
| Arquitetura | `arm64` |
| Versão | `5.15` (GKI, `LOCALVERSION="-android13-8"`) |
| Toolchain | Clang `r547379` |
| Módulos externos | `kernel/xiaomi/sapphire-modules` (`securemsm-kernel`, `graphics-kernel`, `camera-kernel`, `audio-kernel`, `bt-kernel`) |
| Integração | `TARGET_KERNEL_SOURCE` + `INLINE_KERNEL_BUILDING := true` no `BoardConfig.mk` da DT |

Não há script de build próprio: a compilação é feita pelo build do LineageOS junto com a ROM (`m` / `brunch sapphire`).

</details>

<details>
<summary><b>🧹 O que muda em relação à lineage-23.2</b></summary>

A `Kernel-OSS` **não contém** os diretórios/elementos abaixo, presentes na `lineage-23.2`:

- `KernelSU-Next/`
- `SuSFS`
- `Baseband-guard`
- os commits `3e59a76` (adiciona KernelSU-Next/SuSFS/Baseband-guard) e `6aa7786` (suporte UAPI 5/6)

Ela também não traz os demais commits próprios do fork WF (SSG scheduler, Droidspaces, memory/suspend tweaks etc.). Se você quiser **só remover o root e manter o resto**, o caminho é reverter esses dois commits sobre a `lineage-23.2`, não copiar a branch do saroj.

</details>

<details>
<summary><b>📥 Como usar localmente</b></summary>

```bash
git clone https://github.com/WF-DT-Sapphire/kernel_xiaomi_sapphire.git kernel/xiaomi/sapphire
git -C kernel/xiaomi/sapphire checkout Kernel-OSS
```

Ou, no manifest da ROM, troque apenas a `revision` do projeto do kernel para `Kernel-OSS` e sincronize de novo.

</details>

<details>
<summary><b>📄 Documentação original da AOSP (regras de patch)</b></summary>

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
