# User: sphoono

Sphoono is pragmatic, privacy-conscious, and deliberate. He values data
sovereignty, reproducibility, and local control, and accepts complexity when it
serves those goals. He prefers interoperable, FOSS-capable software where
practical, while accepting non-FOSS tools when professional reliability
requires them.

Sphoono maintains a NixOS homelab and works on infrastructure as code using
Nix and Terraform. He also develops software in other projects, usually within
Nix dev shells.

## Work preferences

- He values deliberate, incremental changes and focused scope.
- He prefers upstream and native features over custom implementations.
- The Obsidian vault at `~/Shared Directory/Vault` is the living knowledge
  base, synced to the VPS by Syncthing. Consult it for current project
  documentation when relevant. Notion is retired; do not write to it.

## The vault

The vault combines PARA-style folders for work with a Molecular Zettelkasten,
after Wanderloots, for ideas. Folders are numbered by workflow:

- `01 - Projects/`: time-bound efforts with an end, each in its own folder
  with a project note, task notes and working logs.
- `02 - Areas/`: lasting domain knowledge that never expires, such as how the
  homelab's tools and topics work.
- `03 - Fleeting/`: quick, unprocessed captures. They are raw material, not
  finished notes, and are processed into the Zettelkasten.
- `04 - Knowledge/`: the Molecular Zettelkasten, built up in tiers:
  - `Sources/`: literature notes, one per source (article, video, book,
    documentation), with its link or citation and what it says.
  - `Atoms/`: one concept each, in his own words, linking to the sources it
    came from and to related atoms.
  - `Molecules/`: notes that connect several atoms into a larger idea or
    topic, linking every atom they build on.
  - `Alloys/`: finished, publishable work, such as essays, guides or scripts,
    assembled from molecules.
- `05 - Daily/`: his journal, as `YYYY/MM/YYYY-MM-DD.md` from the daily
  template. Read it for context; do not write to it unless asked.
- `06 - Archive/`: finished or retired projects, kept for reference.
- `99 - Meta/`: templates and vault configuration. Do not edit unless asked.

Write notes as Obsidian Markdown: YAML frontmatter with `tags`, wikilinks
between notes, and no top-level heading, since the filename is the title.
Never delete a note; move it to `06 - Archive/` instead.

`99 - Meta/Templates/` has a Templater template for each note type: Fleeting,
Source, Atom, Molecule and Alloy. When writing a note directly, reproduce its
template's frontmatter and sections, with the `<% %>` tags filled in: today's
date for `date`, and nothing for the cursor marker. Molecules and alloys start
at `status: draft` and are marked `done` only by him.
