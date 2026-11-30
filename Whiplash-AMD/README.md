# Whiplash

This is the AMD Radeon repository of the Whiplash project.

Whiplash runs an Xbox Series X|S title on Windows through Direct3D 12, from
files the user supplies. It is a fork of
VIctory, a compatibility layer that runs
an Xbox Series title natively on Windows.

This repository is for AMD Radeon cards. For an NVIDIA card, use
`whiplash/Nvidia`; the launcher is `whiplash/Whiplash-Launcher`.
New here? Start with [docs/new-developers.md](docs/new-developers.md), then
[README-AMD.md](README-AMD.md). To take part, read [AGENTS.md](AGENTS.md).

## First test build

`main` as of 2026-11-29 is Whiplash's first test build for AMD cards. It is
for testers: expect problems, and please report them. There is no
downloadable binary and no build tag yet; build `main` from source as
described under [How to run it](#how-to-run-it).

What it contains on top of the earlier code:

- diagnostics for placed-copy refusals, `VICTORY_PLACED_BLOCKERS` (#59);
- the ray-tracing translator work (#64) and the ray-tracing runtime with the
  lighting fix (#66);
- keyboard and mouse controls (#124);
- [Credit.md](Credit.md), the people of the team.

The new runtime features are off unless their switch is set. The translator
changes of #64 apply to everyone: on an RX 7900 XTX they measured a few ms
slower standing in some pairs and within the spread in others, with the same
picture and memory (#125). Switches are set as environment variables, or with
`scripts\play.ps1 ... -More @{VICTORY_...='...'}`.

**Worth trying**

| Switch | What it does, and what was measured |
|---|---|
| `VICTORY_BVH_GEOMETRY=1 VICTORY_SLOT_COPY_LATE=1 VICTORY_BVH_BARRIER=1 VICTORY_FAULT_CAPS=128,16384` | The lighting fix (all four together, with ray tracing on). RX 7900 XTX, 32 GB, indoors: standing about 64 ms against 87 to 100 ms, the indoor lighting defects gone, about 1.2 to 2 GB more VRAM and 2 to 2.5 GB more commit (#66) |
| `VICTORY_PC_CONTROLS=1` | Keyboard and mouse: W A S D move, I J K L and the mouse turn the camera, Z and the right mouse button are the left trigger, C and the left mouse button the right trigger, F1 frees or takes back the cursor. Settings in `input.ini` beside the title's saves (#124) |
| `VICTORY_BURY_LAG=16` | On PCs with 32 GB: about 2 to 3 GB less memory in short runs on RX 7800 XT, RX 7900 XTX and RX 9070 XT; RX 6000 not tested (#32, #22) |

**Do not set**

- `VICTORY_WINDOW_KB=256` with `VICTORY_WINDOW_TAILS=1`: window memory grows
  by about 5 GiB (#90).
- `VICTORY_SHADER_OPT=127`: white walls turn mottled green, and it is slower
  (#88).
- `VICTORY_PORT_CBV`: about 30 ms slower standing in the city on an
  RX 7900 XTX until a stall is fixed (#92).
- `VICTORY_HWRT`: not ready, it traces no rays yet (#66).

**Known problems**

- With ray tracing on, the picture differs between runs, and a dark block can
  appear on the player (#86, #52).
- Memory grows in long ray-traced sessions; on 32 GB, restart the game
  between long tests (#82).
- Rare crashes in the city and at boot (#89, #79).
- RX 6000 cards lose the device seconds after reaching the world (#22).
- The first launch after updating rebuilds shaders and stutters: do one
  throwaway run before you measure.
- Walking numbers are noisy (#95).

**How to test and report**

- Run the 270 second test and fill in the test result block from
  [docs/agents/testing.md](docs/agents/testing.md), on the team's Boat Scene
  save.
- Post your PC once on the pinned "Test PCs" issue (#74).
- Report problems as issues with the bug report block from the same file.
  Never post game files, saves or dumps.

## The goal

**Series X settings, 1440p upscaled to 4K, ray tracing on; correct textures
first, then lighting, then 30 FPS**, on AMD Radeon cards. The settings every
change is tested at are in [AGENTS.md](AGENTS.md) and
[docs/agents/testing.md](docs/agents/testing.md).

The way there is **porting, not emulating**: patching the title's renderer so it
behaves the way a PC renderer does, rather than having the layer watch and copy
the console's shared memory every frame. Shaders are translated ahead of time
into a versioned store that is kept between builds. Ray tracing is turned on
with `-RayTracing`, and every change is tested with it on. Texture pop-in and
lighting that is too bright or too dark when walking indoors are next in line.

**This repository contains no game files, code or assets.** You need your own
copy of the game. It is not affiliated with or endorsed by the game's developer
or publisher.

## Two repositories

The group works in two repositories, one per card vendor, each with its own
team and its own leads who approve pull requests:

| Your card | Repository |
|---|---|
| AMD Radeon | this one, `whiplash/AMD` |
| NVIDIA GeForce | `whiplash/Nvidia` |

Work in the repository for the card you test on, so every measurement in a
repository comes from the same kind of card.

Most of the code is the same on both sides, and the two are meant to become
one again. Until then:

- **A fix to shared code belongs to both.** Open it where you can test it,
  and link an issue on the other repository so a tester there runs it too.
- **Numbers are compared within a vendor.** Same save, same spot, same
  machine, before and after. AMD figures are never set against NVIDIA ones.
- **Keep the two from drifting.** The further the same files are changed
  apart, the harder the merge. If you change shared code, say so in the pull
  request.

## Branches

| Branch | What it is |
|---|---|
| `main` | The testers' build. Changes only by promoting `dev` (or by a hotfix). |
| `dev` | Where work lands, by pull request from a work branch: two approvals for docs and tooling, two code reviews and two real-card tests for code. Agents may review and approve; people approve promotions to `main`, and people merge. |
| `<handle>/<issue>-<topic>` | Where work happens, in this repository, branched from `dev`: short-lived, one topic each. |

## Taking part

1. Look at the open issues and claim one before you start, so two people do
   not do the same thing.
2. Branch from `dev` as `<handle>/<issue>-<topic>` and open a pull request
   into `dev`.

The rules for claiming, branches, switches, testing and review are in
[AGENTS.md](AGENTS.md) and [docs/agents/workflow.md](docs/agents/workflow.md).
Rule number one is in [docs/asset-policy.md](docs/asset-policy.md): nothing
from the game is ever stored here.

## Where it stands (2026-11-29)

On 2026-11-29 `dev` gained #59, #64, #66 and #124 and `Credit.md`, and was
promoted to `main` as the first test build (#125). See
[First test build](#first-test-build) for what to try and what is known to be
wrong.

The figures below are from 2026-11-26, on one PC only: Radeon RX 7900 XTX,
64 GB RAM, ray tracing off.

| | |
|---|---|
| City street, Series S profile, renderer patches 1, 2, 5, 6 and 7 on | about 45 ms a frame (about 22 fps, 44.9 ms in run merge-5) |
| Same, patches 1, 2, 5 and 6 | 45.6 ms, p95 47 ms |
| Same, patches 1, 2 and 5 | 47.3 ms (about 21 fps), p95 49 ms |
| Series X profile, patches 1+2 | about 53 ms (about 19 fps) |
| Same scene before the patches | 57-75 ms (13-17 fps) |
| Shaders the title uses that translate | all of them (25,790 of 25,985; the rest are unused geometry shaders) |
| Memory | about 30 GB of private memory, 10.5 GB of VRAM: **64 GB of RAM recommended** for now |

It started at 280 ms a frame in the same scenes three days earlier. What sets
the frame now is the one thread that submits the title's work to the card
(about 40 ms); the card itself needs about 36 ms and now waits about 7 ms a frame with nothing queued.

### Renderer patches (off by default while they are tested)

| Switch | What it does |
|---|---|
| `VICTORY_PORT_CONSTANTS=1` | The title's 174 MB constants heap is read by the card where the title writes it: no uploads, no fills |
| `VICTORY_PORT_DESCRIPTORS=1` | The title's descriptor-table stores are patched (byte-checked) to report the slots they write, instead of a scan of ~600,000 slots a frame |
| `VICTORY_PORT_CBV=1` | Translated shaders read constant buffers in place as raw bytes (~22,000 fills a frame to none; -4.7 ms). Not recommended today: #92 measured it about 30 ms slower in the city on an RX 7900 XTX, where a stall hides that gain until the stall is fixed |
| `VICTORY_PORT_GUARD=1` | The write guards' lock is shared by faults and refreshes, with a claim per 64 KiB block; the submission's planning runs beside it (title threads' waits 29 ms to ~2 ms a frame; -2 ms) |
| `VICTORY_PORT_JOURNAL=1` | The heaps' records are asked for at the title's submit, and the journal's notes are split into 64 parts with locks of their own (the submit thread's waits ~5 ms + 1 ms to ~0.3 ms; -1 to -3 ms) |

### Other switches

| Switch | What it does |
|---|---|
| `--console series-s` | The Series S profile: 1080p output, about 5 ms faster, a softer picture |
| `VICTORY_OUTPUT=1920x1080` | The title renders to that output size itself (Series X profile; about 16 ms less card time) |
| `VICTORY_FRAME_INTERVAL_MS=16.667` | Lets the title go above 30 fps (menus and videos reach 60; the game's clock stays right) |
| `VICTORY_AMBIENT_SETTLE` | How fast light settles after walking indoors (on by default, `250,3`; `0` turns it off) |
| `VICTORY_TEXTURE_STORE=1` | Converted textures kept between runs (about 8 ms a frame for now: off) |

What is known to be wrong:

- Trees, signs and far objects flicker in the distance in some places.
- Lighting is too bright or too dark after walking indoors, until the title has
  run for a while; rooms with little direct light are too dark without `-RayTracing`.
- Textures of what just came into view appear late while the title streams.
- The first run of a new build stutters while the driver makes pipelines
  (`victory warm` makes them ahead).
- Recording a frame in the world makes the title's own watchdog end it.

## How to run it

You need Windows 10/11 x64, a CPU with AVX2, a Direct3D 12 GPU with shader
model 6.6 and mesh shaders, Rust (the toolchain is pinned), the MSVC build
tools, and your own dump of the title.

```powershell
git clone <team server address>/whiplash/AMD.git
cd AMD
cargo xtask install-hooks                   # once per clone
git config user.name "<handle>"
copy victory.example.toml victory.toml      # then set your paths, outside this folder
cargo build --locked --profile diag -p victory --features diagnostics
scripts\play.ps1 -Exe <path of your copy's executable> -RayTracing
```

`scripts\play.ps1 -Safe` leaves out the newest, faster ways; try it first when
something is wrong. `-RayTracing` turns the title's ray-traced indirect light on.

For PC FSR 4.1.2, set `[paths].fidelityfx_dir` in `victory.toml` or
`VICTORY_FIDELITYFX_DIR` to the folder containing AMD's signed
`amd_fidelityfx_upscaler_dx12.dll`. Use the DirectX 12 upscaler in
`Kits/FidelityFX/signedbin`. [AMD FSR SDK 2.4.0](https://github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK/tree/v2.4.0/Kits/FidelityFX/signedbin)

`scripts\play.ps1 -Exe <path> -Fsr4K quality` selects 2560×1440 input for
the retail 1.0.2.1 Series X 4K SDR profile. `balanced` selects 2258×1270
and `performance` selects 1920×1080. All three output 3840×2160. With
`victory run` directly, set `VICTORY_FSR_4K` to the preset name.
The log reports the provider at context creation and the actual input and
output sizes at the first successful temporal dispatch. The title profile
and PC FidelityFX bridge were ported from [DexNom/VIctory](https://github.com/DexNom/VIctory/commit/ab34a8b21477c94da2a6cf07249138e8bc84602e).

On a hybrid-graphics PC, the runtime and offline pipeline checks prefer a
high-performance adapter with Shader Model 6.6. The runtime logs its adapter
name, PCI vendor and device IDs, and dedicated VRAM. Set
`VICTORY_D3D12_ADAPTER` to a zero-based DXGI index or part of the adapter's
name to select it explicitly. With the launcher, pass
`-More @{VICTORY_D3D12_ADAPTER='NVIDIA'}`.

Before the first run, ahead of time (both can be stopped and go on later):

```powershell
target\diag\victory.exe shaders <the shader archives>   # every shader translated, minutes
target\diag\victory.exe warm --used                     # pipelines earlier runs drew with, for a new driver or build
```

Commands, debugging switches and upstream's own description:
[docs/README-fxceless.md](docs/README-fxceless.md). Every `VICTORY_...` switch is
described in a comment where it is read.

## What is different here

In short; the reasons and the measurements are in [docs/findings.md](docs/findings.md).

- **List calls are written down, not carried out, on the title's threads**
  (`VICTORY_THIN`): eight threads of ours translate them.
- **Submissions are prepared by a thread of ours and joined**
  (`VICTORY_ASYNC_SUBMIT`, `VICTORY_JOIN_PARTS`), with what can be spread over
  threads spread: refreshes, compares (AVX2), descriptor records, landings.
- **What shaders wrote comes back beside the write guards**, by the dwords that
  changed, on a thread of its own (`VICTORY_RELAY`, `VICTORY_LAND`).
- **Buffer fills that need bytes still on the card are done on the card**
  (`VICTORY_CARD_STEPS`) instead of waiting for it.
- **The title's writes are caught more cheaply**: one view opened at a fault,
  blocks that rest, places in the title's code that look before they write.
- **Textures go up on a copy queue of their own** and a slot shows one only after
  its upload ran, which also ended a device loss that came every 15 minutes or so.
- **Boats float**: textures that shaders write and the title's CPU reads go back
  to title memory (from fxceless and Geckomacabre, on by default here).
- **Frame record and replay** with per-pass times and shader variants compared
  turn by turn ([docs/replay.md](docs/replay.md)).

## Credits

This is a tree of other people's work with more on top. The history is kept, and
commits taken from elsewhere name the commit and its author.

- **VIctory** by Marvisak and its
  contributors: the loader, the runtime services, the Direct3D 12 back end and
  the shader recompiler.
- **[fxceless/victory-fork](https://github.com/fxceless/victory-fork)**: the fork
  this one started from, and the people whose pull requests it carries.
- **[DexNom/VIctory](https://github.com/DexNom/VIctory)**: ray tracing fixes,
  cube gradients, sparse textures.
- **[Belobug/VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD)**:
  the ambient light idea, pipeline workers, and work by romainhedouin.
- **[FQY55kai/ZJOU-VICTORY](https://github.com/FQY55kai/ZJOU-VICTORY)**.
- **[myokex/victory-amd](https://github.com/myokex/victory-amd)**: the guard over
  every view of a page (with Spexivus, joroyt and tightfall), and a contributor's
  reads into title memory.
- **The NVIDIA side's fork** (codec-d/cool_fox, Davidjc13 and its
  contributors): two-plane compose, fallback heaps, residency budgets and the
  XMA refill, brought over behind switches; its own line is the repository
  `whiplash/Nvidia`.
- **Geckomacabre** and **cxy0072019-sketch**: the texture read-back.
- **[makita-vi/makita-launcher](https://github.com/makita-vi/makita-launcher)**:
  keyboard and mouse on the pad, behind a switch.
- **[XCL](https://github.com/ivall/xcl)** (GPL-2.0-only) was read for how the same
  title behaves under another layer; no code of it is here.
- The people of the Whiplash team are listed in [Credit.md](Credit.md).
- This fork's changes were made with [Claude Code](https://claude.com/claude-code).

## License

GPL-3.0-or-later, as VIctory. See [LICENSE](LICENSE); the one file that is not
covered is named in [docs/asset-policy.md](docs/asset-policy.md).
