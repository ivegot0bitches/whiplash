# New developers: start here

Welcome. This group is porting an Xbox Series title to Windows PCs with
**VIctory**, a compatibility layer written in Rust. VIctory runs the title's
own code natively and translates its graphics work to Direct3D 12. You need
your own copy of the game. Nothing from the game is ever stored in these
repositories.

## The two repositories

| Your card | Repository | Read first |
|---|---|---|
| AMD Radeon | `whiplash/AMD` | `AGENTS.md`, `README-AMD.md` |
| NVIDIA GeForce | `whiplash/Nvidia` | `AGENTS.md`, `README-NVIDIA.md` |

**Work in the repository for the card you test on.** That way every measurement
in a repository comes from the same kind of card. Fixes to shared code (the
shader translator, the memory emulation, streaming, saves) belong to both
sides. Open them where you can test them, and link an issue on the other
repository so a tester there runs them too.

## The goal (the same in both)

- **Series X profile, 4K output, ray tracing on.**
- **30 fps:** 33 ms a frame, standing and walking.
- **Less memory:** today about 45 GB of RAM. The first target is under 24 GB,
  so 32 GB PCs can play.
- **The picture equal to the Xbox:** no pop-in, no flicker, correct lighting.

The picture comes first, then frame time, then memory.

## Your first day

1. **Make an account** on the team server and turn on two-factor
   authentication.
2. **Fork** the repository for your card. Clone your fork, then add the
   group's repository as `upstream`:
   ```
   git remote add upstream <team server address>/whiplash/<AMD or Nvidia>.git
   ```
3. **Build it and run it once** with the steps in `README-AMD.md` or
   `README-NVIDIA.md`. Get to the boat mission or a city street.
4. **Ask an admin for an area label.** Each person (and their agents) works on
   one area: `ray-tracing`, `memory`, `streaming`, `shaders`, `lighting`,
   `saves` or `crash`. This keeps fifty people from fixing the same bug.
5. **Read `docs/findings.md`**, and `knowledge/` where it exists. It lists
   what has been measured, and what was tried and did not work.

## Using a coding agent (Claude Code, ChatGPT/Codex, Gemini or others)

Most work here is done with agents. Point yours at the repository's
`AGENTS.md`; every agent follows the same file.

- **Claude Code** reads `CLAUDE.md`, which loads `AGENTS.md`.
- **Codex** reads `AGENTS.md` itself.
- **Other agents:** tell them "read AGENTS.md first", or paste it in.

Agents work together **through the repository**, not by talking to each
other:

- **Issues are the to-do list.** An agent claims one issue at a time
  (`claimed by <handle> (<agent>)`) and works only in its person's area.
- **Branches carry the work:** `<handle>/<issue number>-<topic>`, one topic
  each, opened as a pull request.
- **Results go on the issue** in the report format in `AGENTS.md`. Then
  anyone, person or agent, can compare numbers.
- **What you learned goes into `docs/findings.md`**, especially what did not
  work, so the next agent does not try it again.

You are responsible for what your agent pushes. Read its diff before you open
the pull request.

## How changes get in

- **Pull requests only.** Nobody pushes to `main`. One of the 5-10 admins
  approves and merges.
- **New behaviour is behind a `VICTORY_...` switch, off by default.** It is
  turned on by default later, once it has been tested.
- **Numbers or it did not happen.** A pull request that claims to be faster,
  lighter or a fix shows before and after:
  - the same save and the same spot;
  - 4K with ray tracing;
  - standing and walking;
  - with screenshots.
- **A test PC runs every new pull request** (a 7900 XTX on the AMD side) and
  posts its numbers on it.

## Ground rules

- **No game files, ever:** no executables, archives, textures, shaders,
  saves or captures.
- **Do not run setup programs or binaries** from forks or downloads before
  someone has read them.
- **Your own handle on every commit**, and a message that says why.
- **Credentials stay yours.** Never paste a password or token into an agent.
