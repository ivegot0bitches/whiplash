# Contributing

How work gets into `main`. It is short on purpose; where it is silent, ask in
the issue or the pull request.

## Before you start

- **Read [docs/asset-policy.md](docs/asset-policy.md).** Nothing from the game
  is ever stored here, in any form. A pull request that breaks this is closed.
- **Look before you build.** Search the issues, and read
  [docs/findings.md](docs/findings.md) for what was already measured and what
  did not work. Much of the work here is done with coding agents, and an agent
  will happily spend an evening rediscovering a dead end somebody wrote down
  last week.
- **Claim the work.** Open a work item, or take an open one: assign it to
  yourself, or say so in a comment if you cannot assign. If you stop, unassign
  yourself and note how far you got.
- **An assigned issue is taken.** Do not open a pull request for an issue
  that is assigned to someone else unless they hand it over in a comment;
  such a pull request is not merged. If you found a better way, say so on
  the issue first. A claim with no update for three days is free again.

## Branches

- Fork the repository and branch from `main`. Name the branch
  `<your handle>/<issue number>-<topic>`, for example
  `avatarmanz/5-bake-uploads`.
- One topic per branch. A branch that fixes a crash and also reworks a pass
  is two branches.
- Keep it short-lived. Bring it up to date with `main` before you open the
  pull request and whenever it falls behind:

  ```
  git fetch origin
  git rebase origin/main
  ```

- No long-running personal lines and no branch per card. If your work only
  makes sense on one vendor's cards, that is what switches are for (below).

Maintainers may push such branches to this repository directly;
everybody else works from a fork. Nobody pushes to `main`.

## What a change looks like

- **Small.** A pull request a reviewer can read in one sitting gets merged.
  A 3,000-line one waits.
- **New behaviour sits behind a switch that is off by default.** Read the
  environment variable once, describe what it does in a comment where it is
  read, and add it to the table in the README once it is worth turning on. A
  switch named in any Markdown file must be read by the code, which
  `cargo test -p xtask` checks. It goes on by default in a later pull request,
  after it has been tested on both vendors' cards.
- **What differs per vendor is decided at run time**, from the adapter the
  layer found, or by a switch a launch profile sets. Do not copy a file to
  make an AMD and an NVIDIA version of it.
- **Commits carry your own handle.** Set `git config user.name` before you
  commit; `local` or the name of a tool tells nobody whom to ask. The message
  says why.
- **Work taken from another fork names its source**: the fork, the commit and
  its author, in the commit message.

## Before you open the pull request

Run what CI runs:

```
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
cargo test --workspace --all-features --locked -- --test-threads=1
```

Then run it. A change to the renderer that was never started on a real card is
not ready for review. If it claims to be faster or lighter, measure it: same
save, same spot, same machine, before and after, and put both numbers in the
pull request.

## Review and merge

- Pull requests are **reviewed and merged by maintainers**. Expect a review
  first, and answer a request for changes before you ask for the merge.
- A change is **tested on an AMD card** before it merges here. How to run
  the test and what to report is in [AGENTS.md](AGENTS.md).
- A change to **shared code** (the shader translator, the memory emulation,
  streaming, saves) also matters on the NVIDIA side: link an issue on
  `whiplash/Nvidia` so a tester there runs it too.
- A **reviewer from the NVIDIA team is welcome on any pull request**, to say
  which parts can be brought over. Their review does not block the merge.
- Results are **compared within one vendor**, against that vendor's own
  earlier numbers, ideally on the same machine. The cards behave differently
  enough that an AMD figure next to an NVIDIA one says nothing.
- If a change **helps one side and hurts the other**, it goes behind a switch
  that is on only where it helps.
- Answer review comments in the pull request, with new commits rather than a
  force-push, so the reviewer can see what changed.

## Who can do what

| | |
|---|---|
| Anyone with an account | Fork, open pull requests, file issues, comment, review |
| Contributors team | The same, and label, assign and close issues and pull requests |
| Maintainers team | The same, and review and merge pull requests |
| Owners | The same, and the organisation's settings and teams |

Maintainers are added as the amount of review grows. If you review others'
pull requests well, expect to be asked.

## Working with a coding agent

Most commits here were written with one, and that is fine. Three things keep
it useful for everybody else:

- **You answer for what you submit.** Read the diff, build it and run it
  before you open the pull request, and say in it what you checked yourself.
- **Write down what you learned.** A measurement, a dead end, a driver
  quirk: add it to [docs/findings.md](docs/findings.md) in the same pull
  request. That file is what the next person's agent reads first.
- **Give your agent this file, the README and the asset policy** before it
  writes anything.

## The other repository

NVIDIA work happens in `whiplash/Nvidia`, with its own team and
leads. Most of the code is the same on both sides, and the two repositories
are meant to become one again, so the less they drift the easier that is.

- If you fix something in shared code here, link an issue there, and the
  other way round.
- If you bring a change over from the other repository, name its commit and
  author in your commit message.
- Some NVIDIA work is in `main` here already, behind switches that are off by
  default. Bringing over the rest is tracked in issues #5, #6 and #7.

## Not in place yet

- CI is not running at the moment. Run the three commands above yourself.
- There is no scripted benchmark in this tree yet, so "same save, same spot"
  is done by hand for now.
- There are no tagged known-good builds yet. `main` is what you build.
