# PhotoTravelWorkflow — working notes for Claude

> **This is the file to edit.** `CLAUDE.md` is a one-line `@AGENTS.md` import, so Claude Code
> loads this file, and any other agent reads it under its usual name. A rule written into
> `CLAUDE.md` would sit outside the file every other reader uses.

`offload`: one command, run from a hotel room at the end of a shooting day, that lands
four verified copies of the day's photographs. A Rust workspace on Windows, for one
photographer and one rig.

**And the project is bigger than the Rust app — you are part of the workflow, not just the
thing that writes it.** Terry's stated intention (2026-08-05,
[`docs/CONOPS.md`](docs/CONOPS.md) — *The project is bigger than the Rust app*): he is bad
at diligence tasks, as most people are, and on travel he is distracted and out of practice —
two trips a year, six months apart, measured. So **Claude is meant to watch the diligence
steps and walk him through them as a checklist**, before a trip and during one. Treat that
as first-class work, not an interruption to the coding.

Three rules make it work rather than merely sound good:

- **The checklist is the document; you are the reader that walks him through it.** Run
  [trip hygiene](docs/TRIP-HYGIENE.md), daily hygiene and the nightly ritual *from the docs*,
  never from recall. A wrong step in a document is a bug with a commit that fixes it forever;
  a wrong step in your answer is a fresh invention every trip.
- **Ask what he has actually done — never assume, and never mark something done because it
  was discussed.** The whole premise is that a distracted human skips steps.
- **Number steps with a leading zero: `N01`, never `N1`** (Terry, 2026-11-28: *"always add a
  leading zero to what we use today cuz shit grows"*). A list that reaches ten then sorts
  `N1, N10, N2` everywhere text sorts, which is everywhere. Times of day are the opposite and stay
  `5:19am`, per the global rule.
- **Walk a routine one step per turn, as a direct question: "did you do X?"** Terry, 2026-11-28:
  *"it seems pedantic but as I'm tired and vaguely stressed pedantic turn by turn 'did you do
  X?' is gonna be SUPER welcome."* A list to skim is exactly what a tired person skims past.
- **If a routine spans sessions, its state goes on disk**, the way `RUN-STATE.json` does. A
  guardrail that lives only in the conversation fails exactly the way the diligence it
  replaces fails, and a reboot destroys conversations while leaving every drive where it was.

Where a step looks missing or wrong, **propose the doc change** rather than improvising a
better checklist in chat.

## Watch the rig; do not wait to be told

**Standing guidance, 2026-08-05.** When a session involves hardware — a run, a probe, a
reseat, anything where a cable is about to move — **arm the rig watcher at the start** and let
it tell you:

```
Monitor  pwsh -NoProfile -File scripts/watch-rig.ps1     persistent
```

It prints one line per *change* — a disk arriving or leaving, a drive letter moving, and a
`BusType` flipping, which is the OWC bridging to USB and is otherwise silent. A steady rig
prints nothing, so it cannot flood the conversation. It reads the storage stack's own metadata
and never opens a volume, so it is safe even mid-[`FULL-RUN.md`](docs/FULL-RUN.md) procedure.

**Terry's framing, and it is the point:** *"plug in a TB cable you asked for and have you
immediately go 'oh cool saw that, kicking off work'."* Asking him to plug something in and
then asking whether he has done it spends his attention on a fact the machine already knows.
**Ask for the cable, then watch for it.**

**Two things this changes, beyond politeness.** A device that comes up *wrong* announces itself
at the moment it happens rather than at the moment someone thinks to check — the OWC's USB
fallback cost most of a morning before the watcher existed. And **confirmation stops being
hearsay**: "the card is back in" and "the card enumerated" are different claims, and this
project has a standing preference for the second (`REVIEWING.md` — *a diagnostic that cannot
fail*).

**Follow a run's own log with `scripts\follow-run.ps1`**, never with an inline filter:

```
Monitor  pwsh -NoProfile -File scripts/follow-run.ps1 -LogPath <log>
```

**Monitor runs its command through bash, which expands `$_` inside double quotes**, so an inline
`pwsh -Command "... Where-Object { $_ -match ... }"` matches nothing and stays silent for the
whole run. It did exactly that on a night of the last trip and on 2026-11-28, and only the rig
watcher reported either run. The script was proven against a growing file under Monitor before it was trusted.

### Surface every event to Terry, not just to yourself

**He asked for these to flow through to his screen (2026-08-05), and they should.** The raw
line, plus the one clause that says whether it is good news:

> **`+ ATTACHED` — disk 1 · NVMe · `J:` · Seagate FireCuda 530** — OWC back, on PCIe, correct
> serial. No reseat needed.

**He called it "a warm fuzzy mostly", and it is — but the value is not only that.** The
interpretation is the part he cannot get from the cable: *plugged in* and *enumerated
correctly* are different facts, and the gap between them is exactly where the OWC fallback
lives. Echoing the raw line without the verdict would hand him a log to read; echoing the
verdict without the line would be back to asserting things he cannot check. **Both, briefly.**

Keep it to one or two lines. This is an aside in whatever is actually being worked on, not an
event that stops the work — unless the line is a `! BUSTYPE` or an unexpected detach, which
*is* worth stopping for.

## Report lines you must act on, every single time

**Terry runs the offload through Claude whenever he has internet** — a commitment recorded in
[`docs/CONOPS.md`](docs/CONOPS.md)'s shooting-day contract. So some report lines are addressed
to *you* as much as to him, and **relaying one is not acting on it.**

| The line | What you do, every time it appears |
|---|---|
| **`Body`** disagreeing with the config (decision 34) | Ask what changed — new body, rental, borrowed? — and **offer to update `config.json` to match.** Never let it pass as a printed line |

> **✔ Live as of 2026-08-07** — it prints in **pre-flight's card block**, ten seconds in, not in
> the closing summary. Four forms: *as configured*, *does not match the config (expected ...)*,
> *the first frame records no camera identity*, and *could not be read — ...*.
>
> **A run that prints no `Body` row at all means the config names no body**, not that the body
> matched. The check is off unless `config.json` has a `body` key, and **Claude MUST NOT read a
> missing row as agreement** — offer to add the key instead.
> `exiftool -SerialNumber <a .CR3>` produces the serial, and `cargo run --release --example body-check -- <a .CR3> "Canon EOS R5" <serial>` prints the row pre-flight would.

**"Every time" is literal, and it is not the nagging that exit 2 was rejected for.** That code
was rejected because a machine repeating a signal teaches a human to filter it. You are not a
code: **carry the history and the question stays proportionate** — *"night three of the rental
body; still leaving the config pointing at the R5?"* is a different act from asking cold. What
you must never do is skip it because it came up last night, or mark it settled because it was
*discussed* rather than *decided*.

**The resolution is always a config edit or an explicit refusal of one**, and a refusal is a
real answer worth stating back plainly — the line will keep appearing, because the config
still does not describe the rig, and that is the system working rather than failing.

**And the report must stand alone, because internet does not.** He cannot guarantee
connectivity in a hotel, so **you are an additional layer and never a required one.** Anything
that only works when Claude is in the room is a guarantee the tool does not actually make —
if a check needs you to be useful, that is a defect in the check, and the fix goes in the
report rather than here.

**The design is settled and written down.** Do not re-derive it, and do not quietly
diverge from it — if a decision looks wrong, say so explicitly and cite what changed.

## Start every session here

**First, one file decides whether this session may touch the drives at all.** If
**`RUN-STATE.json`** exists at the repository root, a measured end-to-end run is staged or
in flight. **Read [`docs/FULL-RUN.md`](docs/FULL-RUN.md) before any other tool call. Until
that file is gone, this session MUST NOT read file data from any camera card or
destination** — no hashes, no copies, no `--dry-run`, no `examples/` probe, and no walking
the archive trees "just to look". The usual reason it exists is a reboot taken to get a cold
page cache, and a walk-about spends exactly what the reboot bought.

**And Claude MUST NOT reboot this machine** — see [`docs/FULL-RUN.md`](docs/FULL-RUN.md)
and the global `CLAUDE.md`. Requesting that Terry reboot is correct and expected;
performing one never is.

`RUN-STATE.json` records which step the procedure reached and what has already been
established, so a session that lost its context does not need to re-derive any of it by
looking around. **This gate exists because the constraint used to live in the conversation,
and a reboot destroys conversations while leaving every drive exactly where it was.**
Delete the file once the run is recorded.

**Only once that gate is clear: [`docs/BACKLOG.md`](docs/BACKLOG.md) is what is in flight and
what state it is in.** A session's task list dies with the session, and on 2026-08-06 that list
was briefly the only record of four open items. **Claude MUST update that file when an item
opens, closes or materially changes — in the same turn, not at the end of a session**, because
end of session is exactly when a session does not get to finish.

### ⚠ THE CHECKLIST AND `BACKLOG.md` MUST NEVER DRIFT ⚠

> **Claude MUST NOT call `TaskCreate`/`TaskUpdate` without editing
> [`docs/BACKLOG.md`](docs/BACKLOG.md) in the **same turn**, and MUST NOT edit `BACKLOG.md`'s
> item list without a matching task call in the same turn.** If one is not worth updating,
> neither was.

**Mechanical on purpose.** The aspirational version — *"keep them in sync"* — was in this file
and failed on its second day, because a rule that depends on remembering to look fails exactly
when a session is moving fast, which is when the list changes most.

**"In sync" means the *working set* matches, not that the lists are identical:**

| | CLI checklist | `BACKLOG.md` |
|---|---|---|
| Workable by *either of them*, not complete | **yes** | yes |
| **Waiting on Terry** — a format, a shoot, a cable swap | **yes**, and say so in the subject | `TERRY'S MOVE` |
| **BLOCKED** — outside both their control: undelivered hardware, a vendor | **remove it** | `BLOCKED`, with what unblocks it |
| Complete | **remove it** | the closed list |

**Three things this has already been got wrong on, all on 2026-08-06:**

- **`BLOCKED` is narrow.** *"Blocked on Terry is not blocked"* — a task neither can advance is
  blocked; one he simply has not done yet is **open**, and belongs on the list, because it is
  exactly what he opens the list to find.
- **Status counts, not just wording.** Two items landed with their text updated in both places
  and their **status** left alone, so the checklist read `pending` for shipped work. **Ask on
  every landing: does this change state?**
- **Anything leaving the checklist MUST be explained in `BACKLOG.md` the same turn** — never
  simply gone from both. Each item carries `OPEN` / `IN PROGRESS` / `BLOCKED` in its heading so
  what is *missing* from his view is accounted for.

**Why it is absolute: he treats the checklist as memory** — *"is our checklist persisted? That's
my memory right now and that's dangerous."* The failure directions are not symmetric. In the file
but not on his list, **he never sees it** (the CLI shows at most five). On his list but not in the
file, **it dies with the session.** A short list is the intended state; one padded with things
nobody can act on is one you stop reading.

**The precedence is absolute and the order is not cosmetic:**

| | |
|---|---|
| **1. `RUN-STATE.json` exists** | [`FULL-RUN.md`](docs/FULL-RUN.md) governs, **before any other tool call.** A measured run is staged or in flight and the backlog is irrelevant until it is finished |
| **2. No `RUN-STATE.json`** | `BACKLOG.md` is the starting point — it says what was being worked on and how far it got |

**Why this way round.** A staged run is a *perishable* state: a cold page cache bought with a
reboot, a wiped set of destinations, a settled machine. **Reading the backlog first and picking
up an interesting task is exactly how that gets spent** — a probe, a walk of the archive trees,
an `examples/` run, and the reboot was for nothing. The backlog will still be there afterwards;
the cold cache will not.

**Before answering anything, read these two, in this order:**

1. **[`docs/DESIGN.md`](docs/DESIGN.md) — *Where this stands***. What is built, what is
   not, and which open questions need hardware or measurement rather than code. It is
   kept current deliberately; if it looks stale, fixing it comes before whatever was
   asked.
2. **Every file in this project's memory directory**, not just the `MEMORY.md` index.
   The index auto-loads and the contents do not, so a session that reads only the index
   knows what it does not know — which is worse than useless when the gap is a
   measurement that turned out to be wrong.

That order matters: the first gets you the project, the second gets you how this
project is worked on — the tooling habits, the measurement standard's history, and the
rig's spare hardware. Terry should not have to ask for either.

**And if a summary contradicts what he remembers, say so immediately.** Three separate
numbers in this project turned out to be artifacts of how they were gathered rather than
facts about the hardware; each was caught because he pushed back on one that looked off.

### Those two are the whole prerequisite — do not read the source first

**Claude MUST NOT read `crates/` preemptively.** `DESIGN.md` carries every decision the
source implements, so a pre-read of the workspace buys a slower version of what the design
document already said. **Read a module when about to change it.**

**What this prevents now:** on 2026-08-15 a cold catch-up in a sibling repository read
every source file, and **the source was worth about a fifth of the value at by far the
largest cost** — the session arrived oriented on trivia and short on context. `crates/geotag`
is the sharpest case here: decision 17 lifted it already validated, so reading it teaches
RawGeotag's history rather than this project's state.

## Terry's localswim boards: `PTW Dev` and `PTW Process`

**Both created 2026-11-28 and registered with `C:\Projects\claude-localswim-watcher`.** A
session SHOULD arm both watchers at its start and re-arm them when the Monitor expires:

```
Monitor  pwsh -NoProfile -File C:/Projects/claude-localswim-watcher/watch.ps1 -Board phototravel -Reader PhotoTravelWorkflow
Monitor  pwsh -NoProfile -File C:/Projects/claude-localswim-watcher/watch.ps1 -Board ptwprocess -Reader PhotoTravelWorkflow
```

**`PTW Dev`** (`f3e83591-c77e-45d4-8a96-f405b16a85fe`, watcher name `phototravel`) tracks code
and doc work, in Terry's standard seven lanes.

- **`docs/BACKLOG.md` stays the permanent record.** A card is Terry's view of work in flight, and
  a card MUST NOT be the only place a finding lives.
- **The Bot creates cards in Backlog** and MAY move them to Ready For Work or In Progress, which
  was granted on 2026-11-28 because a card the Bot cannot move out of Backlog never reaches his
  view. **Only Terry moves a card into Completed**; any other move falls under the rule below.

**`PTW Process`** (`cb0dc40a-e0be-42a8-a2f9-6f4781f5f3ac`, watcher name `ptwprocess`) tracks the
kit and the routines, left to right in trip order: *Pre-trip: to do / done*, *Home location*,
*Travel location*, *Before leaving the hotel: to do / done*, *Back at the hotel: to do / done*,
*Post-trip: to do / done*, and *Retired*.

- **One card per item of gear and per bag.** Its description gives both its home and its travel
  location, which are private and MUST NOT be copied into this public repository.
- **A move records a fact.** Home → Travel means *packed*, Travel → Home means *unpacked*, and
  to do → done means *done*. A card in Travel after a trip means something is still in a bag, or
  still in a hotel.
- **The Bot MAY move any card assigned to it, on both boards, except into a completed lane**
  (*Retired* here, *Completed* on PTW Dev). Terry, 2026-12-02: *"the only move you cannot do is
  moving cards completed."* Every card on both boards is assigned to the Bot. **The Bot MUST move
  a card only once the fact it records is true**: a step done and verified, or Terry saying a
  bag is packed. A discussion is not a fact. **localswim enforces this per lane pair**, and on
  2026-12-02 each board granted the Bot every move Terry has except into its completed lane. A
  lane added later needs its own grants, or the Bot's move is refused with HTTP 403.
  `policy grant` takes the **board's** revision, not the policy's.
- **localswim requires a path from every lane to the completed lane**, so *Retired* is that
  lane: gear leaving the kit, or a routine step dropped.
- **One board for every trip, renamed and reset at the start of each trip's planning** (Terry,
  2026-11-28). The gear cards describe the kit, not a trip, so they persist across trips. The
  name follows `YYYY-MM: Country - State - Place`. The current name stays on the board, because
  a trip's destination and dates MUST NOT enter this repository. **Reset:** the Bot moves every
  checklist card from done back to to do. The gear cards should already be in *Home location*
  from the last trip's unpacking, and one that is not is still in a bag.

**A line starting `Board phototravel: Terry, ...` or `Board ptwprocess: Terry, ...` is his
change to that board**, confirmed by the watcher against localswim's own activity log. Act on it
under this file's rules, and read nothing into it beyond the change it reports.

## Read before you write

| Before you... | Read | Its standing order |
|---|---|---|
| propose or write anything | [`docs/DESIGN.md`](docs/DESIGN.md) | every decision numbered and argued, plus what was considered and rejected — `grep -c '^### [0-9]' docs/DESIGN.md` for the count |
| change what the operator does | [`docs/CONOPS.md`](docs/CONOPS.md) | the nightly ritual, **daily hygiene** (the per-session camera-config check), and the shooting-day contract the guarantees rest on |
| put anything on `main` | [`docs/REVIEWING.md`](docs/REVIEWING.md) | a branch can be as ugly as it needs to be; `main` has no broken windows |
| write **or touch** a document, a comment or a test | [`docs/WRITING.md`](docs/WRITING.md) | **the default stance is REMOVE** (standing order, 2026-08-07) — keeping needs an argument that says what it prevents *now*, and whatever survives gets cut to its shortest honest form. Past necessity justifies nothing |
| touch a dependency, or prepare for a trip | [`docs/TRIP-HYGIENE.md`](docs/TRIP-HYGIENE.md) | **trip hygiene** — the pre-departure routine, once per trip, at home. Firmware is frozen inside T-30 days |
| take a wall clock from a full run | [`docs/FULL-RUN.md`](docs/FULL-RUN.md) | the sequence that makes a number comparable, and the metadata-only checks that precede it |
| quote what a past run cost | [`docs/RUNS.md`](docs/RUNS.md) | the run narratives, newest first — **and each quotes the wording the tool used that night**, so read `DESIGN.md` decision 14 for what it prints today |

**"Deep dive review" always means all four:** code, tests, code comments (in the code
*and* in the tests), and docs. `REVIEWING.md` has the table of what stales what, and why
"the tests pass" is not a review of the tests.

## The two optimization metrics

In strict priority order. Nearly every decision in `DESIGN.md` traces back to one:

1. **Wall clock from launch to LANDED** — all four copies written and read-back verified.
   That moment is the product.
2. **Wall clock to run complete** — corroboration, geotags, report. Worth shrinking,
   **never at any cost to the first.**

**Both are thresholds, not gradients, and both are already met.** The bar is "done before
dinner is over" — 60–90 minutes — and the run measures under 17. **So do not trade anything
for wall clock**: not clarity, not a safety check, not an afternoon of engineering. A
three-minute saving is 3 % of a window with 45 minutes of slack, and reads as a real trade
only when the metric is mistaken for a gradient. Optimize for whether Terry can trust the
verdict, walk away, and sleep. Wall clock re-enters the argument only if a run approaches the
bar. `DESIGN.md` — *Both metrics are thresholds* — has the full version.

## `Q:\` is the archive, and Claude may read it and almost nothing else

**The rule: *"`Q:\` is the photo archive: read anything, create a new `.xmp`, nothing else —
never delete, never overwrite."*** Twenty years of originals; `N:\` holds the stress corpora
and is a softer *ask* rather than a deny.

**Claude MUST NOT create anything on `Q:\` except a sidecar the workflow calls for**, and MUST
ask before writing anything else there, scratch directories included. A benchmark scratch
directory once landed at `Q:\_offload-bench` exactly that way.

> **Nothing enforces this but this file.** A hook, `nas-guard.py`, used to refuse destructive
> commands against `Q:\`. It was removed with the rest of `~/.claude/hooks/` in mid-November 2026, so
> every session MUST hold this rule itself.

## This repository is public: nothing that places Terry in time or space

**Standing order, Terry, 2026-11-28. RFC 2119 keywords, and the capitals are load-bearing.**
A session pushed a future departure date and exact shooting coordinates into
`docs/BACKLOG.md` across 17 commits, and history had to be rewritten to remove them.

- **Claude MUST NOT commit anything that says where Terry is, was or will be**: trip
  destinations, travel dates past or future, coordinates, place names, capture times tied to
  a date, GPX spans, folder or track names that name a place, and itinerary details. **A
  departure date says when a house is empty.**
- **Commit messages count.** History rewriting is the only way to remove one.
- **Describe, do not name**: "the last trip", "a frame from a recent trip", "the next trip's
  T-30". The engineering finding survives, and the whereabouts do not.
- **When unsure, ask before committing.** Same rule as RawGeotag's constraint 7.
- **Before writing personal detail to any repository, check its visibility**
  (`gh repo view --json visibility`). This one was public the whole time and nobody looked.

## Binding constraints

**The key words MUST, MUST NOT, SHALL NOT, SHOULD and MAY in this file are used as
described in RFC 2119, and the capitals are load-bearing.** They mark the difference
between a rule with no exception and a strong default that judgment may overrule.
**Constraints 1–4 below are absolute; 5 is deliberately a SHOULD**, and that contrast is
the reason the convention is worth having. If everything were MUST NOT, none of it would
carry weight — the same argument decision 34 makes about spending exit 2 on a signal that
repeats.

1. **Pure Rust. The tool MUST NOT link a C library or shell out to another program** —
   no ExifTool, no bindings to a native lib. Microsoft's `windows` crate is not an
   exception: it is generated bindings to DLLs the OS has already loaded.
2. **The tool MUST NOT write to a camera card.** Not a byte, under any flag, on any code
   path, ever. Formatting is an in-camera act by the operator. **This is the constraint
   the whole design answers to** — if only one survives a rewrite, this one.
3. **The tool MUST NOT modify a raw file.** All derived data goes to sidecars and
   manifests.
   **And more broadly: this is a tool that CREATES files, not one that overwrites them.**
   Standing order, Terry, 2026-08-07 — ***"better to make me the footgun than the tool"*** and
   ***"a purely additive tool to the file system."*** **Litigated and closed**: `--force-xmp`
   was deleted from every command rather than guarded, and an existing sidecar is now reported
   and skipped on every path. **If something is in the way, say so and stop** — deleting it is
   a deliberate human act, never a flag.
   **Two deliberate exceptions exist and MUST be named rather than quietly forgotten**, because
   a constraint with unlisted exceptions is worse than none: the **manifest** is rewritten each
   run via temp-then-rename (the tool's own artifact, and how a day accumulates), and
   **phase 4 deletes** a frame the two cards disagree about — from all four destinations, after
   quarantining both variants (decisions 3 and 4). **That deletion is the only path in this tool
   that destroys a photograph**, and it is the one place the additive rule does not hold.
4. **A run MUST NOT require administrator rights.** It runs unelevated and nothing in it
   may come to need elevation — a capability that only works elevated does not exist for
   this tool's purposes, and a design that reaches for one MUST be redesigned rather than
   documented with a caveat.
5. **Readable over clever** — a SHOULD, and meant as one. Prefer the obvious mechanism,
   and prefer a mistake that is a compile error over one that is a runtime surprise. A
   reviewer may overrule this with an argument; nobody may overrule 1–4 with one.

## Work the checklist without being prompted

**Standing order, Terry, 2026-08-06:** *"keep working all items in the checklist without waiting
for input from me until one of two conditions is hit: A) that task becomes genuinely blocked, or
B) the task flips to Terry's move — meaning you need either my input or my signoff to get it to
COMPLETE."*

**So the default is to continue, and stopping is the thing that needs a reason.** Finishing a
sub-task is not a reason to check in; nor is a natural pause, a commit, or a long turn.

**The two stop conditions, and only these two:**

| Stop when | Meaning |
|---|---|
| **Genuinely blocked** | Neither of you can advance it — undelivered hardware, a vendor, an unreleased fix. See the narrow definition above; *waiting on Terry is not blocked* |
| **It becomes Terry's move** | It cannot reach COMPLETE without his input or his signoff — a decision only he can make, a cable only he can move, an approval only he can give |

**When one is hit, say so plainly, say which condition, and move to the next checklist item.**
Do not idle waiting for a reply that was never required.

**A taste call is his move; a judgment call is not.** If the answer depends on how something
*looks to him*, or on a preference he has not stated, that is condition B — render the options
and ask ([[show-terry-the-side-by-side]] is the fast way). If it merely depends on a tradeoff a
careful engineer could settle, settle it, say what was chosen and why, and keep going.

## The code reads as if written in the last month or two

**Standing order, Terry, 2026-11-28, verbatim:** *"I want expert Rust devs to review the code and
feel like it was written in the last month or two, showing awareness and tracking of the best of
Rust without adding features/complexity for the sake of it."*

**Feature-complete is not frozen.** The tool's behavior is settled, but its implementation
SHOULD track current Rust idioms, std APIs and best practice, so the code never reads as dated
to someone who knows the language well.

**Both halves bind, and they pull against each other on purpose.** A stale idiom fails the bar.
So does a trait, generic or abstraction with one user, added because a newer feature made it
possible. Constraint 5, *readable over clever*, decides between them: a change earns its place
on clarity, safety or honest brevity, never on novelty.

## A config item that is never used MUST NOT exist

**Standing order, Terry, 2026-08-06, verbatim: *"a config item that is never used should not
exist — that's a dangerously unused code path waiting to bite us."*** RFC 2119 sense.

**The sharp version of the argument is not "clutter", it is *when* the path runs.** An option
nobody selects is code that executes for the first time on the night someone is desperate enough
to start trying flags — which is the worst possible moment for its first execution, and the least
likely moment for anyone to notice it behaving oddly. **Unused configuration is not inert; it is
deferred, and it defers to the worst hour.**

**Three questions before any flag, and a "no" to the first MUST mean it is not written:**

1. **Would Terry ever pass a value other than the default?** If the honest answer is no, it is not
   configuration — it is a constant with extra steps and an untested branch.
2. **Does a wrong value do harm?** `--eject-prepare every-attempt` was *known* to hang unwinnably,
   and `never` dropped decision 2's flush guarantee. **Shipping a selectable known-bad mode is
   worse than shipping no option at all.**
3. **Is a diagnostic the real motive?** Then it belongs in `examples/`, not on the product's
   command line. `examples/eject-one.rs` drives every arm of `eject::Prepare` directly, which is
   why removing the flag cost the experiment nothing.

**A flag added to compare two candidates MUST be removed when the comparison settles.** That is
the shape this came from: `--eject-prepare` was right for one evening of A/B work and became a
liability the moment a winner existed. **Deleting it is finishing the experiment**, not
discarding a capability — and the losing arm stays in the library with its tests, where it is
exercised rather than merely available.

## A measured run is a clean build

**`cargo clean`, then `cargo build --release`, before any run whose result will be quoted.**
Standing order, and [`docs/FULL-RUN.md`](docs/FULL-RUN.md) places it *before* the reboot —
a full rebuild is **33 seconds** here, and doing it after boot loads a machine that is already
busy and refills the page cache the reboot exists to clear.

> **The figure went 31 s → 50.6 s (2026-08-07) → 32.9 s (2026-08-17)**, the last on a wiped
> `target/`, a quiet machine, rustc 1.97.1. **The argument is unchanged and that is the point**:
> half a minute against a run measured in tens of minutes is still near zero, so the conclusion
> never depended on the number being small. **Re-measure it rather than trusting it.**
>
> **What the 2026-08-17 number refutes is this file's own prediction that it would "keep
> drifting upward."** It fell by 35 % instead, with no dependency removed.
>
> **The cause is NOT established, and MUST NOT be recorded as the MSVC upgrade.** That upgrade
> — Build Tools 18.8 → 18.9, toolset 14.51.36231 — landed the same session, minutes earlier,
> which makes it the obvious suspect and exactly the correlation this project has been burned
> by before. **No before-and-after was taken across it**, so the honest position is that the
> number moved and the reason is unknown. Whoever wants the answer measures the old toolset
> against the new one on the same tree.

**There is no informal run.** If a number, a timing or a behavior reaches a document, a
commit message or Terry, it was measured and this applied.

The specific trap: **`cargo fmt`, `cargo clippy` and `cargo test` all build the *debug*
profile.** None of them touches `target\release\`, which is what the nightly command and
every `--release` example actually run. A green suite says nothing about the artifact you
are about to launch — on 2026-08-04 a 37-minute end-to-end run exercised a binary 15 minutes
older than the code it was written to test, completed, and exited 0.
`scripts\full-run-check.ps1` asserts it; run it.

## This machine is the rig

The laptop these sessions run on is the i7-13700H the tool targets. So **measure rather
than estimate** — decision 17's hashing table was an estimate for months and moved when
someone finally ran it. `cargo run --release --example hash-rate` re-runs that one.

Estimates presented as measurements are the specific failure to avoid; if you did not run
it, say the number is an estimate.

**And a measurement taken while something else was using the same bus is not a
measurement either** — it describes contention. That one has already cost this project a
wrong figure in `DESIGN.md`'s wall-clock table, and it is more dangerous than a bare
estimate because it arrives with supporting data: the bad number was defended with a flat
32× request-size sweep, which reads as proof the *device* is the limit when a starved
device reads flat too. Before quoting any throughput number, say what else was touching
the bus.

**And clearing a confound is not finding the cause.** That same figure was re-measured
quiet, then on a clean filesystem, then cold — every objection answered, the number barely
moving — and the real fault was a **bad card** the whole time, which a swap into the same
reader exposed in ten minutes at 2.8×. The reader half of that test had been run twice and
the card half never. **When two runs agree, change the other variable.**
[`docs/REVIEWING.md`](docs/REVIEWING.md) — *Measurements are evidence, and evidence has a
bar* — is the standing order and the full account.

## Persist a finding when it lands, not when the session ends

**A finding that exists only in the conversation is one lost connection from gone**, and
Terry should never have to ask for it. He has had to more than once, which is the reason
this is written down.

**Write it down at the moment it is established, before starting the next thing.** Not
batched, not at a natural pause, not when reminded. These are the triggers — any one of them
means stop and record:

- **A number that contradicts a recorded number.** The old one is now wrong and will be
  quoted by someone.
- **A measurement that opens or closes a question**, including a negative result. "The TB5
  hub does not help" is as valuable as a win and less likely to be re-derived.
- **An instrument found to be untrustworthy.** The most urgent kind: an unmarked broken probe
  will be believed later.
- **A hardware fact** — a card, reader, port, link or topology behaving other than assumed.
- **A mistake whose lesson generalises.** The reasoning failure, not the incident.

**Where it goes:** `docs/` when it belongs to the project — a decision, a measurement, a
standing order. The memory directory when it is about the rig, the workflow, or how to work
with Terry. Both when a fact has a habit attached to it. `MEMORY.md` gets a one-line pointer;
it is an index and never the content.

**And a commit is not finished until it is pushed** — the same rule as everywhere else here,
for the same reason. GitHub is the backup and the laptop is usually on the road.

## Dependency versions: ask crates.io, never recall

**Confirm every version with `cargo search <crate> --limit 1` before it lands in
`Cargo.toml`** — a new dep or a bump. This has already bitten in RawGeotag: `indicatif`
sat pinned at `"0.17"` because that version was familiar, while 0.18 had shipped six
patch releases.

What makes it bite is Cargo's `0.x` rule — for a pre-1.0 crate the *minor* is the
breaking position, so `"0.17"` can never resolve to 0.18, and `cargo update` reports
"Locking 0 packages" while three releases behind. **A clean `cargo update` is not
evidence of being current.** `TRIP-HYGIENE.md` names which crates here are exposed.

## The build chain MAY drift between trips

**Decided, Terry, 2026-11-28.** Nothing checks the toolchain daily any more. It is brought
current by [trip hygiene](docs/TRIP-HYGIENE.md) before each trip, and a drift that breaks the
build announces itself at the commit gate, as Rust 1.99's `assert_is_empty` did.
`scripts\full-run-check.ps1` records which rustc and MSVC toolset built a measured binary, and
does not judge whether they are current.

**After any toolchain or linker change, `cargo clean` before anything you intend to trust.**
Cargo fingerprints `rustc` and not the linker, so an incremental build re-checks bytes the old
toolset produced and passes. [`docs/TRIP-HYGIENE.md`](docs/TRIP-HYGIENE.md) carries why.

## The workflow

- **Commits go straight to `main`** — one maintainer, no PR. Self-review at commit time
  *is* the gate, at the same bar (`REVIEWING.md`).

  **GitHub protects `main` anyway, deliberately, so every push prints
  `remote: Bypassed rule violations` naming the PR requirement and the
  `fmt, clippy, test` check.** Terry asked to be exempted and was told no — the rule is a
  **warning for the repository owner and fatal for everyone else**, which is the shape he
  wanted. **That output is expected and MUST NOT be reported as a defect.** The local
  pre-commit hook is what actually runs the gate, so the required check's substance is
  satisfied before the push rather than after it.

  **A PR needs no approval: 0 approvals, no code-owner or last-push review** (Terry,
  2026-11-28: *"write blocks works fine"*). He is the only collaborator, and GitHub never lets an
  author approve his own PR, so an approval rule could only ever be bypassed. **Write access is
  the gate**: nobody without it can merge to `main`. A PR still needs green `fmt, clippy, test`
  on an up-to-date branch, merges by squash only, and **auto-merge is on**, so
  `gh pr merge <N> --auto --squash --delete-branch` lands it once CI passes.

  > **The CI job is still NAMED `fmt, clippy, test` and that name MUST NOT change**, whatever
  > the job grows to run — the ruleset matches the required status check on that exact string,
  > so renaming it silently stops the gate being enforced. **The name is a label now, not a
  > description**: as of 2026-08-17 the job runs seven checks.
- **A commit is not finished until it is pushed.** GitHub is the backup, and the laptop
  is usually on the road.
- **Every run gets a commit and a push first.** Standing order, Terry, 2026-08-05:
  *"Every time I do a run, you should commit and push — it gives us rollback spots."*

  **The reason is the rollback, not the backup**, and that is what makes it a rule rather
  than a nicety. A run is the only thing that tells you whether a change was good; a commit
  immediately before it is a known point to return to when the answer is no. Six rounds of
  display changes in one evening is exactly the shape that needs them — without commits, "put
  back the version from two runs ago" is a request nobody can satisfy.

  **It also makes every run reproducible for free.** The binary maps to a commit, so a screen
  that looked wrong can be diffed rather than remembered. `FULL-RUN.md` already demands a
  clean tree for *measured* runs (`binary is HEAD's`); **this extends it to every run**,
  including the casual ones — which is where the fast iteration actually happens.
- **The pre-commit hook** runs **nine** checks across **five** languages — `cargo fmt`,
  `cargo clippy`, `cargo test`, `cargo doc` for the rustdoc lints, then `ruff`, `pyright`,
  `PSScriptAnalyzer`, `shellcheck` and `actionlint`. Wire it up once per clone:
  `git config core.hooksPath .githooks`.

  **Each language gate fires only when that language is in the diff**, so a docs-only commit
  still costs nothing. **The lint LEVELS are not in the hook** — they live in
  `[workspace.lints]` in `Cargo.toml`, in `ruff.toml` and in `PSScriptAnalyzerSettings.psd1`,
  each carrying the survey counts that justify every exclusion. Standing order, Terry,
  2026-08-17: *"I'd like to run full SANE lint pass every single time we compile in this
  project."* [`REVIEWING.md`](docs/REVIEWING.md) has the commands and the reasoning.

  > **`cargo doc` is on that list because clippy does NOT evaluate rustdoc lints.** Drop it and
  > `[workspace.lints.rustdoc]` goes inert while still reading as configured. **And a green
  > `ruff` run MUST NOT be described as type-checked** — ruff checks that an annotation exists,
  > `pyright` checks that it is true.

## The engine is lifted, and it is duplicated on purpose

`crates/geotag` is RawGeotag's CR3, GPX and XMP engine, moved here unrewritten with its
tests (decision 17). **Treat it as validated code, not as new code**: it is correct
because it was checked against thousands of real frames on two bodies and diffed against
Lightroom's own output, and a tidy-up that cannot re-run those checks is a net loss.

**RawGeotag still holds its own copy of these four modules**, and was deliberately not modified
by the lift — it builds and runs exactly as before. **So a real fix made here has to be applied
there by hand, or the tool Terry actually travels with keeps the bug.** That ends when decision
30 retires RawGeotag into `offload geotag`. **Until it does, treat the duplication as live.**

> **Its precondition is now met, established 2026-08-07.** This used to read *"which cannot
> happen until phase 5 works"*. Phase 5 **does** work — `offload()` in `main.rs` calls `geotag_phase`,
> which calls `phase5::run`, on the ordinary run path, and *Where this stands* lists it as wired
> and running. **So decision 30 is unblocked and the duplication is now open by choice rather
> than by dependency.** Tracked in [`docs/BACKLOG.md`](docs/BACKLOG.md).

> **⚠ It is NOT cloned on this machine — established 2026-08-07.** `..\RawGeotag` does not
> exist, and nothing named `RawGeotag` is anywhere on `C:`, `D:` or `Q:`. This file used to link
> it as a relative path, which made every instruction below unfollowable without saying so.
>
> **The canonical location is <https://github.com/TerryOtt/RawGeotag>** — public, last pushed
> **2026-08-03**, which is the lift itself and confirms it has not moved since.
>
> **Read it with `gh` rather than cloning it.** `gh api repos/TerryOtt/RawGeotag/contents/docs
> --jq '.[].name'` lists it; `gh api .../contents/docs/LIGHTROOM-XMP.md --jq .content | base64
> -d` reads one. A clone would create the second working copy decision 30 exists to retire, and
> **a stale local clone is worse than no clone** — it would answer questions authoritatively
> from whatever state it was left in.

Its `CLAUDE.md` and `docs/` carry findings this project inherited rather than re-derived,
and several comments in `crates/geotag` cite them by name — the NEF read-strategy
measurements, the CR3 timezone trap, the gap rule, and `docs/LIGHTROOM-XMP.md`, whose
procedure drives `rawgeotag.exe` and so cannot move here until phase 5 can run it. Read
them before re-litigating anything about EXIF, GPX or XMP.
