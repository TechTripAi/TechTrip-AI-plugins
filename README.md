# TechTrip-AI-plugins

<p align="center">
  <img src="img/FellowshipOfTheAgents.png" alt="TechTrip-AI-plugins: everything TechTrip AI releases, in one catalog" width="100%" />
</p>

**Catalog 1.2.0** · updated 2026-12-18 · plugin versions are in [the table below](#what-is-in-the-catalog)

**[Install and update](#install-and-update)** for Claude Code, GitHub Copilot CLI, Codex, Grok Build, Gemini CLI and other tools · [which plugin works where](#supported-tools) · [full reference](docs/install.md)

**Everything TechTrip AI releases, in one catalog.** Add this marketplace once and install what
you need. Nothing is hosted in this repository: it is the index, and every entry points at the
repository where that plugin lives. The same file serves Claude Code, GitHub Copilot CLI, Codex
and Grok Build.
Every TechTrip plugin ships a tour skill: a menu-driven tour that teaches you how to use it
and hands you the exact prompts to type, so "how did this work again?" three weeks from now is
never a search. Each plugin names its own; the "Start here" column below gives it.

## What is in the catalog

| Plugin | Version | What it does | Lives in | Start here |
|---|---|---|---|---|
| claude-sessions | 0.6.1 | **Claude Code only.** Find, list, resume and summarize past Claude Code sessions across every project on this machine or just the current directory: directory, session id, status, last active, the last thing you said, and the exact resume command; plus a brief or full summary of any session, on screen or as a markdown file, that tells you what happened, where it stands and what it cost. Flags sessions still running elsewhere so you do not fork them by accident. | [techtrip-claude-plugins](https://github.com/TechTripAi/techtrip-claude-plugins) | `/claude-sessions:sessions-briefing` |
| techtrip-secondbrain | 0.2.25 | One-command bootstrapper for a generic LLM Wiki second brain on a fresh Mac: Obsidian, the claude-obsidian companion, a clean vault, the Obsidian MCP server, source-fetch skills (YouTube, X, voice, code, NotebookLM), git sync and backup. Harness-agnostic skills with Claude Code, Cursor and Copilot templates. | [techtrip-secondbrain](https://github.com/TechTripAi/techtrip-secondbrain) | `/techtrip-secondbrain:brain-dump` |
| claude-obsidian | 1.9.8 | **Claude Code only.** TechTrip AI's maintained fork of [AgriciDaniel's claude-obsidian](https://github.com/AgriciDaniel/claude-obsidian) (MIT), a self-organizing AI second brain for Obsidian + Claude Code. Maintained independently; original credit and license retained. Installed for you by techtrip-secondbrain, or on its own from here. | [claude-obsidian](https://github.com/TechTripAi/claude-obsidian) | its README |
| techtrip-education | 0.4.1 | A study partner for certifications, training and any topic you want to learn. It plans first (your mission, sources you approve, a phased study plan), then teaches, works through steps with you and quizzes you. Each subject keeps its place as plain files, so you pick up where you left off from any session or AI tool, and you can export a Markdown packet of your lessons at any time. | [techtrip-education](https://github.com/TechTripAi/techtrip-education) | `/techtrip-education:study-orientation` |
| techtrip-photography | 0.2.2 | Non-destructive image tools for photographers. HEIC to TIFF: iPhone and other HEIC photos become TIFF files that hold exactly the pixels the original decodes to, with capture date, location, lens data and colour profile kept. Convert a whole folder or tick the files you want, watch a progress window, and stop at any time; every output is verified against its original. Metadata: read the fields that are set on one file or a folder, on screen, with an optional markdown file for a folder, and say whether Facebook or Instagram would flag each image. AI attribution: scan a file or a folder for the marks Photoshop, Lightroom or Topaz Photo left, then write a new copy without the ones you choose, with camera data, caption, copyright and the photographer credit kept. An original is never changed or deleted and an existing file is never replaced. HEIC to TIFF is macOS only. | [techtrip-photography](https://github.com/TechTripAi/techtrip-photography) | `/techtrip-photography:photo-expert` |

This catalog is the only marketplace for all of them; the plugins' own repositories carry no
public marketplace of their own. More will land here as they are built, including packs for
engineering and business.

## Install and update

Add this catalog to your tool once, then install what you need from it. The examples use
`techtrip-education`; put any name from [the table above](#what-is-in-the-catalog) in its
place, after checking [Supported tools](#supported-tools).

In Claude Code:

```
/plugin marketplace add TechTripAi/TechTrip-AI-plugins
/plugin install techtrip-education@TechTrip-AI-plugins
/techtrip-education:study-orientation
```

The first line registers the catalog, the second installs one plugin, the third starts its
tour. In the other tools, typed in a terminal:

| Tool | Add the catalog once | Install a plugin |
|---|---|---|
| GitHub Copilot CLI | `copilot plugin marketplace add TechTripAi/TechTrip-AI-plugins` | `copilot plugin install techtrip-education@TechTrip-AI-plugins` |
| Codex | `codex plugin marketplace add TechTripAi/TechTrip-AI-plugins` | `codex plugin add techtrip-education@TechTrip-AI-plugins` |
| Grok Build | `grok plugin marketplace add TechTripAi/TechTrip-AI-plugins` | `grok plugin install techtrip-education --trust` |
| Gemini CLI and other tools | No catalog; the skills CLI reads the plugin's repository | `npx skills add TechTripAi/techtrip-education -g` |

**Updating, uninstalling and the notes for each tool are in
[docs/install.md](docs/install.md).** Install a plugin by one route per tool: a second
copy shows every skill twice.

### Supported tools

| Plugin | Claude Code | Copilot CLI | Codex | Grok Build | Gemini CLI and other tools |
|---|---|---|---|---|---|
| techtrip-education | Yes | Yes | Yes | Yes | Yes, with `npx skills add` |
| techtrip-photography | Yes | Yes | Yes | Yes | Yes, with `npx skills add` |
| techtrip-secondbrain | Yes. Claude Code runs the setup | After setup | After setup | After setup | After setup |
| claude-obsidian | Yes | No | No | No | No |
| claude-sessions | Yes | No | No | No | No |

- **techtrip-secondbrain** is installed and set up from Claude Code. Its setup then links
  the skills into the folders the other tools read, so they can drive the same vault. Its
  README has the detail.
- **claude-obsidian** depends on Claude Code's hooks, and **claude-sessions** reads Claude
  Code's own session store. Neither is offered for another tool. Copilot CLI, Codex and
  Grok Build still list both, because they read the same catalog file, so each one's
  description opens with "Claude Code only.".

What stands behind each "Yes", with tool versions and dates, is in
[docs/install.md](docs/install.md#what-has-been-run).

## How TechTrip AI repositories are organized

```
TechTripAi/
├── TechTrip-AI-plugins        this catalog: .claude-plugin/marketplace.json, README, LICENSE
├── techtrip-claude-plugins    Claude Code–only tools, several plugins under plugins/<name>/
│   └── plugins/claude-sessions
├── techtrip-secondbrain       a product: one plugin at the repository root
├── techtrip-education         a product: one plugin at the repository root
├── techtrip-photography       a product: one plugin at the repository root
└── claude-obsidian            a maintained fork: one plugin at the repository root
```

One repository per domain. A domain that only makes sense inside Claude Code may hold several
small plugins in one repository; the catalog points at each with a `git-subdir` entry. A domain
that serves other harnesses too is one plugin at its repository root, with many skills, and the
catalog points at it with a `url` entry, the one form every harness that reads this file accepts. Related skills inside
a plugin stay flat under `skills/` and share a name prefix, or each carries a domain word
that makes it clear standing alone; they are never grouped by folder, which the Agent
Plugins specification forbids.

### Naming

- Products carry the `techtrip-` prefix (`techtrip-secondbrain`): the plugin name travels
  without the organisation, as `/techtrip-secondbrain:brain-dump`, so it has to be distinctive
  on its own.
- Forks keep their upstream name (`claude-obsidian`).
- Claude-specific tools are named for what they do (`claude-sessions`).
- A published name never changes. Labels change through `displayName`; an unavoidable rename
  goes through this catalog's `renames` map so existing installs migrate.

The full specification, with worked examples and the decisions behind it, is
[docs/packaging.md](docs/packaging.md).

## Releases

Each plugin's own `plugin.json` is its version of record; the entry here mirrors it, and a
release is complete only when both say the same thing. The commands that pick up a release
are in [docs/install.md](docs/install.md), per tool.

## License

[FSL-1.1-MIT](LICENSE.md). Functional Source License: free to use, modify and redistribute
for anything except a competing product, and it converts to MIT two years after each release.
Each plugin repository carries its own license file.

## Credits

Built by [Terry Trippany](https://github.com/TechTripAi) (Try AI Solutions) with Claude Code.
The "Fellowship of the Agents" artwork is TechTrip's.
