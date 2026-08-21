# Workspaces — Polaris over a folder of markdown (design)

> Status: DRAFT 2026-07-27, awaiting owner approval.
> A foundational model change spanning both front-ends (desktop + iPad).
> Relates to `docs/IOS.md` (the iPad folder-grant converges with i7),
> `docs/DRAFTS.md` (the sidecar already self-ignores inside a repo), and the
> principles in `design/DESIGN.md`.

## What it is

Polaris stops being a one-file-at-a-time editor and becomes a **workspace over
a folder** — you connect a folder (often a git repo), and Polaris lets you
reach, open, and create any markdown document in it. The folder is the home;
git, when present, is just what that folder *is*.

This is the shape every markdown tool that won already has — Obsidian's vault,
iA Writer's Library, Bear's library. Single-file was the anomaly. The model to
borrow from is **a calm Obsidian vault**, not VS Code: same *structure* (a
workspace over files), opposite *density* (no panels, no marketplace, no
noise).

**The writing surface does not change.** Still one warm page, one document,
one voice. A workspace only changes how you *reach* documents, never how you
write them.

## Design decision #1: the model is `Document` → `Workspace`

A **Workspace** is a connected root folder plus the one document currently
open. The existing `Document` model is unchanged; the app gains "which
workspace, and which file within it." One document is open at a time. Switching
documents swaps the open buffer (autosave flushes on the way out — already how
Polaris behaves); there are **no tabs and no panes**.

## Design decision #2: summoned, never docked

A persistent file tree is a panel, and `design/DESIGN.md` is categorical:
*no panels, toolbars, or badges in the writing surface.* So navigation is
**summoned and recedes** — two surfaces, both of which appear on a keystroke
and get out of the way:

- **The switcher** (primary; used constantly) — a fuzzy finder over every
  markdown doc in the workspace. It matches on the **relative path**, so
  `blg/hlo` finds `blog/2026/hello.md`; results show the path to disambiguate
  nested files. Summon, type, Enter, gone. Keyboard-first.
- **Library** (secondary; orientation) — a full-screen browse **mode**,
  reusing the drafts-browser pattern Polaris already has (a view mode, not a
  panel). Rendered as a **typographic outline** of the workspace — folders as
  quiet section headers, files listed beneath, keyboard-navigable, Enter to
  open. A table of contents of your writing, *not* a VS Code tree with
  chevrons and file-type icons.

No sidebar, ever. If a design ever wants a docked tree, it has left Polaris.

## Design decision #3: the switcher is also how you create

Creating a document is a **writing act**, not file management — and Polaris
already does it (`polaris new`, untitled → save-as). In a workspace it folds
into the switcher, so it adds **no new surface**:

- Summon the switcher and type a path. If it **matches** an existing doc,
  Enter opens it. If it **doesn't match**, the action becomes **"Create
  `<path>.md`"** — Enter creates and opens it. One tool, open *and* create
  (Obsidian's beloved behaviour).
- **Cmd+N** stays as "new untitled, name it on save," for when you don't want
  to name up front.
- Naming accepts a **relative path** and defaults to the **current document's
  folder** (editing `blog/x.md`, a new doc lands in `blog/` — zero friction
  for the common case).

## Design decision #4: folders are made by naming a document into them

When a typed path points into folders that don't exist yet —
`blog/2026/hello.md` — Polaris creates the intermediate directories
(`mkdir -p`) as a side effect of placing the document. **A folder is a
consequence of where a piece of writing lives, never a thing you manage.**
That removes any need for a "New Folder" command and keeps every
organizational act on the writing side of the line. (Standard behaviour —
VS Code and Obsidian both create intermediate folders on new-file-by-path.)

## The scope line (the whole point)

The workspace **navigates, opens, and creates writing.** It is not a file
manager.

- **In:** open any doc (switcher / Library), create a doc (switcher / Cmd+N),
  name/rename a doc (Cmd+R already exists), create folders *implicitly* by
  naming a doc into a path.
- **Out:** move files between folders, drag-and-drop reorganization, bulk
  operations, a persistent tree with context menus. That is Finder's job.
- **Undecided — delete** (open question #2): the one genuinely destructive,
  most-Finder-ish act. Leaning *out of v1*, or a single guarded per-doc delete
  later — never a tree operation.

The test: the moment there is a right-click "New File →" on a docked tree, the
calm is gone and Polaris has become a lesser VS Code.

## Reaching a workspace

- **Desktop:** `polaris <folder>` opens a workspace; `polaris <file.md>` still
  opens a lone file (decision #5 below); `polaris` with no argument reopens the
  last workspace (or the welcome on first run). A short list of recent
  workspaces.
- **iPad:** a security-scoped **folder** picker
  (`UIDocumentPickerViewController` in folder mode), with the grant persisted
  as a bookmark. This is the biggest single lift in the whole direction — it
  changes the app's entry model from `DocumentGroup` (single-file by nature) to
  a folder-scoped workspace with Polaris's own navigation. **It converges with
  `docs/IOS.md` i7:** the same folder grant that a workspace needs is the grant
  that unblocks the drafts/notes sidecar on iOS. One mechanism, two payoffs.

## Scanning the folder (nested, good-citizen)

- Recursively list markdown (`.md`, and likely `.markdown`/`.mdx` — open
  question #6), **skipping the noise**: dotfiles/dotdirs (`.git`), the
  `.polaris/` sidecar, and — because the folder is often a repo — anything
  matched by **`.gitignore`**, so `node_modules/` and build output never
  pollute the switcher. The list stays *your writing*.
- Cache the listing; refresh on workspace open and on summon (cheap at
  writing-repo sizes).

## How this sits with drafts and git

- **Drafts stay exactly as they are** — personal, local, snapshot-based, a
  lightweight scratch history distinct from git (the owner wants both layers,
  like VS Code's local history *and* source control). Inside a connected repo
  the `.polaris/` sidecar **self-ignores** (its `*` gitignore, per
  `docs/DRAFTS.md`), so drafts-in-a-repo is a solved problem, not a new one.
- **Git is substrate, not a feature (in v1).** The folder merely *being* a repo
  — respecting `.gitignore`, drafts self-ignoring — is the entire git story for
  v1. There are **no git operations in the UI.** Surfacing a file's git history
  as a second, quieter version timeline (beside drafts) is a real and appealing
  later idea, but it is explicitly out of scope here.

## Where the code lives

- **Desktop (iced):** a `Workspace` concept (root path + cached file list +
  `.gitignore` filter); the switcher as an overlay (reuses the Find-overlay
  infrastructure); the Library as a view mode (reuses the drafts-browser mode);
  a CLI arg for a folder. Document open/create/rename go through the existing
  `Document` + save-as machinery.
- **iPad (SwiftUI):** the folder picker + security-scoped bookmark; the switcher
  as a summoned sheet; Library as a view; the entry-model shift off
  `DocumentGroup`. Reuses `polaris-core` unchanged.
- The recursive scan + `.gitignore` matching is pure logic — a candidate for
  `polaris-core` (or a small shared crate) so both front-ends share it and it
  is unit-testable.

## Milestones

- **W1 — Workspace + switcher (desktop).** `polaris <folder>`; recursive
  markdown scan (respect `.gitignore`, skip dotdirs/`.polaris/`); the
  fuzzy switcher that **opens or creates** (non-matching path → create,
  `mkdir -p`); Cmd+N untitled; path-relative save defaulting to the current
  doc's folder. **Done when:** point Polaris at a nested repo, summon, fuzzy-
  jump to any doc, and create a new one by typing a path — all keyboard, no
  panel.
- **W2 — Library view mode (desktop).** The full-screen typographic outline of
  the workspace; keyboard nav; Enter opens.
- **W3 — iPad workspace entry.** Folder picker + bookmark (the i7-unblocking
  grant); switcher + Library in SwiftUI; entry-model shift off DocumentGroup.
- **Later (separate):** git history as a version timeline; delete (if decided
  in); iPhone layout.

Sequencing opinion: **build the switcher first** — it alone delivers "reach or
create any doc." Library is orientation, not the workhorse, and can follow.

## Open questions

1. **Supersede vs. coexist.** Does a workspace replace single-file entry, or do
   both live — `polaris file.md` opens one file, `polaris <folder>` opens a
   workspace? Proposed: **coexist** (a lone file is still valid; a workspace is
   the richer mode).
2. **Delete.** In or out of v1? Proposed: **out of v1** (or a guarded per-doc
   delete later; never a tree op).
3. **Vocabulary.** User-facing name for the browse mode and the concept —
   "Library" (mode) over a connected "folder"/"workspace"? Proposed: the writer
   sees **"Library"**; they connect a **folder**.
4. **Recent workspaces + reopen-last-file.** Remember recent folders and, per
   workspace, the last-open document? Proposed: **yes** to both.
5. **iPad entry timing.** W3 is the big lift and doubles as i7's storage unlock.
   Does the workspace direction now come *before* finishing i-parity (i6+), or
   run alongside it? (Roadmap question, owner's call.)
6. **File types.** `.md` only, or also `.markdown` / `.mdx`? Proposed: `.md`
   plus `.markdown`; `.mdx` later if wanted.
