# Install, update and uninstall

The full reference for every tool the TechTrip catalog serves. Back to the
[README](../README.md).

**On this page:** [Claude Code](#claude-code) · [GitHub Copilot CLI](#github-copilot-cli) · [Codex](#codex) · [Grok Build](#grok-build) · [Gemini CLI and other tools](#gemini-cli-and-other-tools)

Add this catalog to your tool once, then install what you need from it. The examples use
`techtrip-education`; put any name from the
[catalog table](../README.md#what-is-in-the-catalog) in its place. Check
[Supported tools](../README.md#supported-tools) first: two of the plugins are for Claude
Code only.

Install a plugin by one route per tool. Copilot CLI, Codex, Grok Build and Gemini CLI all
read the shared `~/.agents/skills` folder as well as their own plugins, so a plugin
installed from this catalog and again with `npx skills add` shows every skill twice.

## Claude Code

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

## GitHub Copilot CLI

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

## Codex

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

## Grok Build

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

## Gemini CLI and other tools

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

Add `--scope workspace` to install into the current project only. It needs Gemini CLI
0.68.0 or later. To update, run the same command again.

Gemini CLI uses its own authentication, which no TechTrip plugin configures. Set it up
with a Gemini API key on a project that has billing enabled. See
[Google's API key instructions](https://ai.google.dev/gemini-api/docs/api-key). Never
store the key in a folder a plugin manages.

## What each plugin adds

A plugin's own README gives its install commands with the name filled in, and anything
that plugin needs beyond them: `techtrip-photography` needs `exiftool`, and
`techtrip-secondbrain` runs a setup from Claude Code. `techtrip-engineering` is private
and installs from a checkout; its README has those commands.

## What has been run

As of 2026-12-18: Claude Code is where every plugin is built and used. Codex 0.166.0 and
Grok Build 2.0.15 list every entry of this catalog, and `techtrip-photography` was
installed and removed in both. Copilot CLI 1.0.128 installed `techtrip-photography`,
`techtrip-education` and `claude-sessions` from a copy of this catalog, and loads every
skill of the cross-harness plugins. `image-metadata` and `paired-partner` were then run
in Codex, Grok Build and Copilot CLI from installed copies, and each used the plugin's own
scripts. `npx skills` 1.11.0 finds the skills of a plugin repository.
`bash scripts/check.sh --harnesses` repeats the listing check in whichever of Codex, Grok
Build and Copilot CLI is installed.

