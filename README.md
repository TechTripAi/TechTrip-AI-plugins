# TechTrip-AI-plugins

<p align="center">
  <img src="img/FellowshipOfTheAgents.png" alt="TechTrip-AI-plugins: everything TechTrip AI releases, in one catalog" width="100%" />
</p>

**Catalog 1.2.0** · updated 2026-12-18 · plugin versions are in [the table below](#what-is-in-the-catalog)

**[Install and update](#install-and-update):** [Claude Code](#claude-code) · [GitHub Copilot CLI](#github-copilot-cli) · [Codex](#codex) · [Grok Build](#grok-build) · [Gemini CLI and other tools](#gemini-cli-and-other-tools) · [which plugin works where](#supported-tools)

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
place. Check [Supported tools](#supported-tools) first: two of the plugins are for Claude
Code only.

Install a plugin by one route per tool. Copilot CLI, Codex, Grok Build and Gemini CLI all
read the shared `~/.agents/skills` folder as well as their own plugins, so a plugin
installed from this catalog and again with `npx skills add` shows every skill twice.

### Claude Code

Typed inside Claude Code:

```
/plugin marketplace add TechTripAi/TechTrip-AI-plugins
/plugin install techtrip-education@TechTrip-AI-plugins
/techtrip-education:study-orientation
```

The first line registers the catalog on your machine. The second installs one plugin at
user scope, so it is available in every project. The third starts its tour.

To update:

```
/plugin marketplace update TechTrip-AI-plugins
/plugin update techtrip-education@TechTrip-AI-plugins
```

The first line refreshes the catalog; the second moves one plugin to its latest release.
Then run `/reload-plugins` or start a new session. Auto-update is off for third-party
marketplaces by default; turn it on for this one under **Marketplaces** in `/plugin` if
you want releases without the two commands. To remove a plugin:
`/plugin uninstall techtrip-education@TechTrip-AI-plugins`.

### GitHub Copilot CLI

Typed in a terminal:

```
copilot plugin marketplace add TechTripAi/TechTrip-AI-plugins
copilot plugin install techtrip-education@TechTrip-AI-plugins
```

To update:

```
copilot plugin marketplace update TechTrip-AI-plugins
copilot plugin update techtrip-education
```

Copilot CLI refreshes a catalog you added yourself only when you run those commands,
unless you set `autoUpdate: true` on the catalog's entry in your Copilot user settings. To
remove a plugin: `copilot plugin uninstall techtrip-education`.

### Codex

Typed in a terminal:

```
codex plugin marketplace add TechTripAi/TechTrip-AI-plugins
codex plugin add techtrip-education@TechTrip-AI-plugins
```

To update, refresh the catalog and run the add command again. Codex has no separate
update command; adding a plugin that is already installed installs the version the
catalog now lists.

```
codex plugin marketplace upgrade TechTrip-AI-plugins
codex plugin add techtrip-education@TechTrip-AI-plugins
```

To remove a plugin: `codex plugin remove techtrip-education@TechTrip-AI-plugins`.

### Grok Build

Typed in a terminal:

```
grok plugin marketplace add TechTripAi/TechTrip-AI-plugins
grok plugin install techtrip-education --trust
```

`--trust` lets the plugin's skills load; without it Grok Build shows what it would install
and stops. To update:

```
grok plugin marketplace update TechTrip-AI-plugins
grok plugin update techtrip-education
```

To remove a plugin: `grok plugin uninstall techtrip-education`.

Grok Build also loads the plugins Claude Code has installed on the same machine. If the
plugin is already installed in Claude Code, it is already in Grok Build, and installing it
again is the second copy described above.

### Gemini CLI and other tools

Gemini CLI, Cursor and any other tool that reads Agent Skills take a plugin's skills
straight from its repository with the [skills CLI](https://skills.sh). It needs Node.js.

```
npx skills add TechTripAi/techtrip-education -g
```

It asks which tools to install for. `-g` installs for your user account, into
`~/.agents/skills`; leave it off to install into the current project only. To update:
`npx skills update -g`. To remove: `npx skills remove -g`.

Gemini CLI can also install from the repository itself, into `~/.gemini/skills`, which no
other tool reads:

```
gemini skills install https://github.com/TechTripAi/techtrip-education.git --path skills
```

Each plugin's own README gives the same commands with its name filled in, plus anything
that plugin needs beyond them.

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

What stands behind each "Yes", as of 2026-12-18: Claude Code is where every plugin is
built and used. Codex 0.166.0 and Grok Build 2.0.15 list every entry of this catalog, and
`techtrip-photography` was installed and removed in both. Copilot CLI 1.0.128 installed
`techtrip-photography`, `techtrip-education` and `claude-sessions` from a copy of this
catalog, and loads every skill of the cross-harness plugins. `npx skills` 1.11.0 finds the
skills of a plugin repository. `bash scripts/check.sh --harnesses`
repeats the listing check in whichever of Codex, Grok Build and Copilot CLI is installed.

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
are in [Install and update](#install-and-update), per tool.

## License

[FSL-1.1-MIT](LICENSE.md). Functional Source License: free to use, modify and redistribute
for anything except a competing product, and it converts to MIT two years after each release.
Each plugin repository carries its own license file.

## Credits

Built by [Terry Trippany](https://github.com/TechTripAi) (Try AI Solutions) with Claude Code.
The "Fellowship of the Agents" artwork is TechTrip's.
