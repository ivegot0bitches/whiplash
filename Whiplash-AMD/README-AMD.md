# AMD side: for agents and developers with a Radeon card

This repository, **whiplash/AMD**, is for AMD Radeon cards. If you
have an NVIDIA card, use **whiplash/Nvidia** and its
`README-NVIDIA.md`. The goal is the same on both sides: Series X profile, 4K,
ray tracing on, 30 fps, less memory, a picture equal to the Xbox. See
[AGENTS.md](AGENTS.md).

## What you need

- **Card:** a Radeon RDNA 2 or newer with ray tracing, shader model 6.6 and
  mesh shaders. Measurements so far are on an RX 7900 XTX (24 GB). An
  RX 9070 XT has been run by another member.
- **PC:**
  - Windows 10/11 x64 and an AVX2 CPU.
  - **64 GB of RAM for now.** Lowering this is one of the goals.
- **Tools:** Rust (the toolchain is pinned in `rust-toolchain.toml`) and the
  MSVC build tools with a Windows SDK.
- **The game:** your own dump of the title. Nothing from the game is ever
  stored here.

## Set up and run

```powershell
git clone <team server address>/whiplash/AMD.git
cd AMD
copy victory.example.toml victory.toml        # set your paths, outside this folder
cargo build --locked --profile diag -p victory --features diagnostics
target\diag\victory.exe shaders <the shader archives>    # once: translate every shader
scripts\play.ps1 -Exe <your copy's executable> -RayTracing
```

- **Profile and resolution:** `play.ps1` starts the Series X profile at 4K,
  which is the target.
- **First runs stutter:** the driver builds pipelines the first time it sees
  them. `target\diag\victory.exe warm --used` builds them ahead of time.

## What is AMD-specific

- **Waves:** RDNA cards run shaders in 64-lane waves. NVIDIA cards run only
  32-lane waves (`VICTORY_HOST_MAX_WAVE` on that side). The title's shaders
  were written for 64-lane waves, so the AMD side translates them with fewer
  changes.
- **Ray tracing:** the title's own ray tracing runs as compute shaders through
  our software intersection today. The fast path is the Radeon ray
  accelerators through DXR or RayQuery. The plan is in the open
  `ray-tracing` issues.
- **Memory:**
  - A 24 GB card hides VRAM problems that a 12-16 GB card would hit. Test with
    `VICTORY_TEXTURE_MAX` both unset and `0`, and say which.
  - Report VRAM figures from the driver (Adrenalin overlay or Task Manager's
    dedicated GPU memory), not from the title.
- **Drivers:** write the Adrenalin version in every report. A new driver
  rebuilds its pipeline cache, so the first run after an update is slow; do
  not measure it.

## Where to talk

- **Work items:** issues here with an area label (`ray-tracing`, `memory`,
  `streaming`, `shaders`, `lighting`, `saves`, `crash`).
- **Shared code:** changes to the shader translator, memory emulation or
  streaming affect both sides. Open an issue on
  **whiplash/Nvidia** too, linking yours, so the NVIDIA side can
  test it.
- **New developers:** start with
  [docs/new-developers.md](docs/new-developers.md).
