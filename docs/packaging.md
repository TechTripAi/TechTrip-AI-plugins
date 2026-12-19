# Packaging, naming and shipping TechTrip plugins

**Status:** in force
**Last updated:** 2026-12-19
**Owner:** Terry Trippany (Try AI Solutions)

This is the one specification for how a TechTrip AI plugin is packaged, named, presented,
discovered, installed and released. It covers both halves of the question: the architecture
(repositories, plugins, skills, catalog entries) and the presentation (names, descriptions,
READMEs, install wording).

Every other file points here and does not restate it: the catalog `README.md` keeps a short
summary for users, and each repository's `CLAUDE.md` and `AGENTS.md` carry one line that
links to this page. When a rule changes, it changes here first.

## 1. The rules in brief

1. **One catalog.** Users add `TechTripAi/TechTrip-AI-plugins` once and install everything
   from it. No plugin repository is a public marketplace of its own.
2. **One repository per domain.** Engineering, education, knowledge and so on each get one
   repository.
3. **The audience decides the shape.** A domain that only makes sense inside Claude Code may
   hold several small plugins in one repository. A domain that serves other harnesses too is
   one plugin at the repository root, with many skills.
4. **Names go by type and never change after publication.**
5. **Skills are flat, and each name stands on its own.** Related skills share a prefix
   where one fits. Every plugin also ships a tour skill, under a name of its own.
6. **Unreleased work is private and unlisted, under its final name.** It gets a catalog
   entry when it is ready to ship, and not before.
7. **`plugin.json` is the version of record.** The catalog entry mirrors it.

## 2. Where a plugin lives

| The plugin is | Repository | Layout | Catalog entry |
|---|---|---|---|
| Useful in other harnesses too (Copilot CLI, Codex, Grok Build), or has an installer, tests or templates | Its own, `TechTripAi/techtrip-<domain>` | One plugin at the repository root, skills under `skills/` | `{ "source": "url", "url": "https://github.com/TechTripAi/techtrip-<domain>.git" }` |
| Small and only meaningful inside Claude Code | `TechTripAi/techtrip-claude-plugins` | `plugins/<name>/`, one directory per plugin | `{ "source": "git-subdir", "url": "TechTripAi/techtrip-claude-plugins", "path": "plugins/<name>" }` |
| A maintained fork | The fork's repository | As upstream | `{ "source": "url", "url": "https://github.com/TechTripAi/<upstream-name>.git" }` |

Why the split: a `git-subdir` entry is not in GitHub Copilot CLI's documentation (1.0.128
does install one), so a plugin that has to install everywhere sits at the root of its
repository. A plugin in
`techtrip-claude-plugins` that later needs another harness moves to its own repository.

**Source types.** An entry uses `url` or `git-subdir` and nothing else. The `github` form
is not used: Claude Code and Copilot CLI read it, but Codex 0.166.0 and Grok Build 2.0.15
drop such an entry from the catalog without an error (found 2026-12-18). The `url` value
is the full `https://github.com/<owner>/<repo>.git` address. `scripts/check.sh` fails on a
`github` entry, and `bash scripts/check.sh --harnesses` asks Codex, Grok Build and
Copilot CLI to list the catalog and fails when one drops an entry. A tool that is not
installed on the machine is skipped.

**Manifests.** A cross-harness plugin carries two, with the same version and description:
an [Agent Plugins 1.0.0](https://agent-plugins.org) `plugin.json` at the repository root,
which Copilot CLI and Codex read first, and `.claude-plugin/plugin.json`, which Claude
Code and Grok Build read. The plugin's health check fails when the two disagree. A
Claude-only plugin carries the `.claude-plugin/` manifest alone.

This repository is the catalog only. It holds `marketplace.json`, the README, this `docs/`
folder and the health check. It never holds plugin code.

## 3. Naming

| Thing | Rule | Example |
|---|---|---|
| Product plugin and its repository | `techtrip-<domain>`. Repository name, catalog entry name and manifest name are the same string. | `techtrip-secondbrain`, `techtrip-education` |
| Fork | Keeps the upstream name. | `claude-obsidian` |
| Claude-only tool | Named for what it does. | `claude-sessions` |
| Skill | Lowercase kebab-case. Related skills in one plugin share a prefix, or each carries a domain word that makes it clear and distinctive standing alone. | `study-partner`, `study-quiz`; `image-transform-tools` |
| Tour skill | Named by the plugin, in its domain's own word for getting oriented. It carries the plugin's skill prefix where the plugin has one. No two plugins use the same name. | `brain-dump` in `techtrip-secondbrain` |
| Health-check skill, where a plugin has one | `<domain>-doctor`. | `secondbrain-doctor` |
| Catalog `category` | The domain, one word or kebab-case. | `claude-code`, `knowledge`, `engineering`, `education`, `photography`, `business` |

Further rules:

- **The plugin name names the domain, not a persona and not a maturity level.** A persona
  such as "partner" belongs in a skill name or in a skill's trigger phrases. Words such as
  "beta" or "preview" never go in a name, because a name cannot change later.
- **The `techtrip-` prefix is there because the plugin name travels without the
  organisation.** Users type `/techtrip-secondbrain:brain-dump` and
  `techtrip-secondbrain@TechTrip-AI-plugins`, so the name has to be distinctive alone.
- **A published name never changes.** It is the install id stored in every user's settings.
  Labels change through `displayName`. An unavoidable rename goes through the catalog's
  append-only `renames` map so existing installs migrate.
- **Skills are never grouped into subfolders.** They stay flat under `skills/`; the Agent
  Plugins specification forbids nesting. A shared prefix does the grouping.
- **A skill's name has to work with no plugin name in front of it.** Claude Code and
  Copilot CLI show `techtrip-photography:photo-expert`; Cursor, Codex, Gemini CLI and
  other tools that read a skills folder show only `photo-expert`, beside every other
  installed skill. A shared prefix is the usual way to keep a plugin's skills together and
  distinctive there (`study-partner`, `study-orientation`). Where no single prefix fits the
  skills, each name carries a domain word of its own instead (`image-transform-tools`,
  `photo-expert`), and a bare generic name such as `transform-tools` is never used.
- **A tour skill's name is unique across the catalog.** A skill's name is its folder name,
  and a harness that keeps every skill in one folder has no plugin namespace to tell two
  apart, so two plugins with a tour of the same name could not be installed side by side.
  The same holds for every skill of a cross-harness plugin, which is what the prefix or
  the domain word is for.

  | Plugin | Tour skill |
  |---|---|
  | `techtrip-secondbrain` | `brain-dump` |
  | `claude-sessions` | `sessions-briefing` |
  | `techtrip-education` | `study-orientation` |
  | `techtrip-photography` | `photo-expert` |
  | `techtrip-engineering` | `eng-playbook` |
- **Anything new is lowercase kebab-case.** `TechTrip-AI-plugins` keeps its capitals because
  renaming a marketplace breaks every install.

## 4. From first commit to release

### While it is being built

- The repository is private and carries its final name from the first commit.
- The version stays at `0.x`.
- It is in no catalog. The catalog lists only what a user can install today.
- It is loaded from a checkout, either for one session or as a development marketplace:

  ```
  claude --plugin-dir /path/to/techtrip-<domain>
  ```

  ```
  claude plugin marketplace add /path/to/techtrip-<domain>
  claude plugin install techtrip-<domain>@techtrip-<domain>
  ```

- A skill that is not ready sits in an `incubator/` folder beside `skills/`. Plugin
  manifests read only `skills/`, so an incubator skill never reaches an installed copy.
- A plugin is installed from exactly one place per machine. Never the catalog and a local
  folder for the same plugin, and never a personal `~/.claude/skills` copy of a plugin
  skill. Two copies leave the bare `/name` pointing at whichever loaded first.

### Shipping it

1. The repository's own health check is green.
2. The README, CHANGELOG, license file and tour skill are in place (section 5).
3. The repository is made public.
4. One entry is added to this catalog's `marketplace.json`, with `name`, `source`,
   `description`, `category` and `version`. The catalog's `metadata.version` is bumped
   because an entry was added.
5. A row is added to "What is in the catalog" in the catalog `README.md`.
6. `bash scripts/check.sh` is green in the catalog.

Nothing is renamed at this point. The entry is the only change a user sees.

### Releasing a new version

1. In the plugin's repository: bump `version` in every manifest it ships, set the version
   line at the top of its README (section 5), add a dated CHANGELOG heading, run its health check, commit and push.
2. In this catalog: set the entry's `version` to the same string, set the plugin's Version
   cell and the date on the top line of the README, run
   `bash scripts/check.sh`, commit and push. The check reads each plugin's live manifest
   from GitHub, so it reports a mismatch until step 1 is pushed.

Claude Code gives users a new copy only when the version goes up, so a change without a
bump does not reach anyone.

## 5. How a plugin presents itself

### Catalog entry

- `description` says what the plugin does for the user in plain words, starting with the
  outcome. A Claude-only plugin's description opens with "Claude Code only.", because
  Copilot CLI, Codex and Grok Build list every entry of this file and the description is
  what a user sees there. It is what people read when browsing `/plugin`, so it stands on its own.
- `category` is the domain (section 3).
- `keywords` are the words someone would search for.
- `author`, `homepage`, `repository` and `license` are filled in on every entry.

### README

- Product and catalog READMEs open with the shared TechTrip banner
  (`img/FellowshipOfTheAgents.png`).
- Directly under the banner, in this order, before anything else:
  1. **The version line**: `**Version x.y.z** · updated YYYY-MM-DD`, linking the CHANGELOG.
     The version is the one in `plugin.json`; the date is the day of that release. The
     catalog README says `**Catalog x.y.z**` (its `metadata.version`) with the date of its
     last change, and carries each plugin's version in a Version column of its table.
  2. **The install link line**: one line that links the `Install and update` section and
     names the tools, so the route is one click from the top of the page.

     ```
     **[Install and update](#install-and-update)** for Claude Code, GitHub Copilot CLI, Codex, Grok Build, Gemini CLI and other tools
     ```

     A Claude-only plugin's line links the section and says `Claude Code only`.
- Then one paragraph on what it does and the skills it includes with a prompt to try for
  each.
- **`## Install and update`** is one short section, about thirty lines: Claude Code's
  three commands in a code block; one table with a row each for GitHub Copilot CLI, Codex,
  Grok Build and "Gemini CLI and other tools", giving the install commands from section 6
  with the plugin's name filled in; one sentence linking the catalog's
  [docs/install.md](install.md) for updating, uninstalling and per-tool notes; and what
  the plugin needs beyond the commands (system packages, a setup step). A plugin with a
  terminal setup step may give Claude Code's commands in their `claude plugin …` form.
- **Update and uninstall commands are written once**, in the catalog's `docs/install.md`,
  and a plugin README links there and does not repeat them. The catalog README has the
  same short section and links the same page. A plugin that is not in the catalog yet
  installs from a checkout, so its table also says what to run after a pull.
- A README has no separate `Update`, `Updating` or `Other AI tools` section. What a plugin
  has to say about using one set of files from several tools or machines goes in a section
  named for that.
- A Claude-only plugin has the same section with the Claude Code part alone and one
  sentence saying why no other tool is offered.
- Then requirements and the license.
- The version line is checked, not trusted: a plugin's health check compares it with
  `plugin.json`, and the catalog's `scripts/check.sh` compares the catalog line and the
  Version column with `marketplace.json`.

### Skills

- Every plugin ships a tour skill (section 3): a menu-driven tour that teaches, hands the
  user the exact prompts to type, and never runs anything itself. Its `description` carries
  the word "tour" and the phrase "how do I use", so a user reaches it in plain words
  ("give me the study tour") without knowing its name.
- A worker skill's `description` carries the plain-language phrases a user would say, so the
  agent reaches for the skill without a slash command. It stays within 1024 characters so
  Copilot CLI does not skip it.
- Skills follow the Agent Skills format: `skills/<name>/SKILL.md`, with `name` equal to the
  directory name.
- A cross-harness skill's frontmatter carries Agent Skills keys only: `name`,
  `description`, `license`, `compatibility`, `metadata`, `allowed-tools`. Copilot CLI
  1.0.128 refuses to load a skill with any other key, Claude Code's `argument-hint`
  included, and still reports the plugin as installed (found 2026-12-18). The plugin's
  health check fails on any other key.

### What a skill needs from the machine

Three small rules. None depends on a harness or an operating system, and none asks for a
script that does not already exist in the plugins.

1. **Declare it.** A skill that runs scripts carries a `compatibility` line in its
   frontmatter: the tools the scripts need, the systems they run on, and the script that
   reports what is missing. One line, at most 500 characters. No tool acts on the field
   (Claude Code "accepts the field but doesn't act on it"); it is for the reader and the
   agent. Copilot CLI 1.0.128 loads a skill that carries it (checked 2026-12-19). A tour
   runs nothing and has no such line. The plugin's health check fails when a skill with
   scripts has none.
2. **Check quietly, every run.** Each entry script confirms its tools as its first act:
   silent when they are there, and when one is not, one line naming the tool and the
   command that installs it, then exit 3 (exit 4 when the operating system is not
   supported). This costs milliseconds and no model turn, so there is nothing to remember
   between runs and nothing to recheck after an update. A skill never runs a separate
   check step before its work.
3. **Report on request.** One script answers "is this machine ready": a row per
   requirement with its state and the fix. It runs when the user asks or after a failure,
   and it installs nothing. A skill's tool check is `preflight.sh`; the health check of a
   whole set-up system is a `doctor` (`techtrip-secondbrain`, `claude-sessions`).

A slow check, one that takes seconds or calls a service, belongs in the report and never in
the quiet check. Only a plugin that has one records when it last ran, as
`techtrip-secondbrain` does under `~/.config/techtrip-secondbrain/`. A plugin with a setup
of its own may keep its requirements in a manifest in place of rule 1's line, as
`techtrip-secondbrain` does in `manifest.json`.

### Promises every plugin keeps

Advise, never install. Read-only and local unless the README says otherwise. Complete,
copyable values. The full list is in the `techtrip-claude-plugins` README.

## 6. Discovery and install, by harness

Supported: Claude Code, GitHub Copilot CLI, Codex and Grok Build, all from this one
catalog file. Gemini CLI and any other tool that reads Agent Skills are served by the
skills CLI, which takes the skills from the plugin's repository.

| Harness | Install | Update | Uninstall |
|---|---|---|---|
| Claude Code | `/plugin marketplace add TechTripAi/TechTrip-AI-plugins`, then `/plugin install <name>@TechTrip-AI-plugins` | `/plugin marketplace update TechTrip-AI-plugins`, then `/plugin update <name>@TechTrip-AI-plugins`, then `/reload-plugins` or a new session | `/plugin uninstall <name>@TechTrip-AI-plugins` |
| GitHub Copilot CLI | `copilot plugin marketplace add TechTripAi/TechTrip-AI-plugins`, then `copilot plugin install <name>@TechTrip-AI-plugins`. Root-level plugins only. | `copilot plugin marketplace update TechTrip-AI-plugins`, then `copilot plugin update <name>` | `copilot plugin uninstall <name>` |
| Codex | `codex plugin marketplace add TechTripAi/TechTrip-AI-plugins`, then `codex plugin add <name>@TechTrip-AI-plugins` | `codex plugin marketplace upgrade TechTrip-AI-plugins`, then the same `codex plugin add` again. Codex has no update command; adding an installed plugin installs the version the catalog now lists. | `codex plugin remove <name>@TechTrip-AI-plugins` |
| Grok Build | `grok plugin marketplace add TechTripAi/TechTrip-AI-plugins`, then `grok plugin install <name> --trust` | `grok plugin marketplace update TechTrip-AI-plugins`, then `grok plugin update <name>` | `grok plugin uninstall <name>` |
| Gemini CLI, Cursor and anything else that reads `SKILL.md` | `npx skills add TechTripAi/<repo> -g`. It asks which tools to install for; without `-g` it installs into the current project. | `npx skills update -g` | `npx skills remove -g` |

Gemini CLI also has its own
`gemini skills install https://github.com/TechTripAi/<repo>.git --path skills`, which
installs into `~/.gemini/skills`. With `-g`, `npx skills add` writes to the shared
`~/.agents/skills` whichever tool is named. Linking skill folders from a
clone is for development only and belongs in the README's developing section.

**One route per tool.** Copilot CLI, Codex, Grok Build and Gemini CLI read
`~/.agents/skills` as well as their own plugins, and Grok Build also loads the plugins
Claude Code has installed on the same machine. A README says so in one sentence, because
a plugin installed twice shows every skill twice.

**What has been run.** As of 2026-12-18: Codex 0.166.0 and Grok Build 2.0.15 list every
entry and installed `techtrip-photography` from a copy of this catalog. Copilot CLI
1.0.128 installed `techtrip-photography`, `techtrip-education` and `claude-sessions` from
a copy of it, and its install, update and uninstall commands are the ones above. A route
is described as supported only for a tool in this table.

**Hooks.** A hook command uses `${CLAUDE_PLUGIN_ROOT}`. Claude Code sets it, and Codex
and Grok Build set it too for compatibility. A cross-harness plugin never depends on a
hook: what a hook does is also reachable by asking the skill, and the README says which
tools run the hook.

Gemini CLI uses its own authentication, which no TechTrip plugin configures. A plugin's
README tells the user to set up a Gemini API key on a project with billing enabled and
links to Google's instructions without restating them.

Inside a session, a skill is found by its description: the user asks in plain words and the
agent picks the skill. That is why the description rule in section 5 matters.

## 7. Worked examples

### A cross-harness domain: education (shipped)

A study partner is useful outside Claude Code, so it is a product in its own repository.

- **Repository and plugin:** `TechTripAi/techtrip-education`, one plugin at the repository
  root.
- **Skills:** `study-partner`, flat under `skills/`, plus the tour, `study-orientation`.
  Later skills share the `study-` prefix.
- **Catalog entry:** a `url` source pointing at the repository, with `category` set to
  `education`.

  ```json
  {
    "name": "techtrip-education",
    "source": { "source": "url", "url": "https://github.com/TechTripAi/techtrip-education.git" },
    "description": "A study partner for certifications, training and any topic you want to learn. ...",
    "version": "0.2.0",
    "category": "education"
  }
  ```

- **Discovery:** the catalog's "What is in the catalog" table, and `/plugin` in Claude Code.
- **Install in Claude Code:** `/plugin install techtrip-education@TechTrip-AI-plugins`,
  then `/techtrip-education:study-orientation`.
- **Install elsewhere:** Copilot CLI, Codex and Grok Build install it from the same
  catalog. Gemini CLI and other tools take it with
  `npx skills add TechTripAi/techtrip-education -g`.

### A cross-harness domain: engineering (in development)

The same pattern, one plugin for the whole domain.

- **Repository and plugin:** `TechTripAi/techtrip-engineering`, one plugin at the repository
  root. Private and unlisted until it is ready to ship.
- **Skills:** flat under `skills/`. `paired-partner` plans a story and works it one step
  at a time over a planning root; `eng-playbook` is the tour. Further engineering skills
  join them over time, each with a name that stands on its own.
- **Install while it is private:** from a checkout, by each tool's own route. Its README
  gives the commands for Claude Code, Copilot CLI, Codex, Grok Build and `npx skills`.
- **Catalog entry, when it ships:** a `url` source, with `category` set to `engineering`.
- **Install in Claude Code, when it ships:**
  `/plugin install techtrip-engineering@TechTrip-AI-plugins`, then
  `/techtrip-engineering:eng-playbook`.

### A Claude-only tool: claude-sessions (shipped)

It reads Claude Code's own session store, so it means nothing in another harness.

- **Repository:** `TechTripAi/techtrip-claude-plugins`, under `plugins/claude-sessions/`.
- **Name:** for what it does, without the `techtrip-` prefix.
- **Catalog entry:** a `git-subdir` source with `path` set to `plugins/claude-sessions`, and
  `category` set to `claude-code`.
- **Install:** `/plugin install claude-sessions@TechTrip-AI-plugins`. Offered for Claude
  Code only; its README and the catalog's supported-tools table say so.

## 8. What this page does not cover

- Which domains are planned, in what order, and any pricing. Those are not public.
- How a particular plugin works inside. That is in the plugin's own repository.
