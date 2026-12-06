---
name: release
description: Release a new version of Payload Protocol - find the changes since the last tag, choose the version, change it in the two places, write the release note for players in English, add it as the itch.io devlog to docs/itch.md, and make the web zip. Use when the user asks to release, bump the version, write a release note, a changelog, or an itch.io devlog, or says 發版, 升版, 改版本號, release note, devlog.
---

# Release a Version

This skill makes a release ready. The user commits, merges, tags, uploads, and posts. Claude cannot post to itch.io or to GitHub releases.

Talk to the user in Traditional Chinese (zh-TW). Keep identifiers, paths, and commands in English.

## 1. Find the Changes

1. Find the last tag: `git describe --tags --abbrev=0`.
2. List the changes since the tag: `git log --oneline <tag>..HEAD` and `git diff --stat <tag>..HEAD`.
3. Sort each change into one of these groups:

   | Group | Example | In the release note |
   | --- | --- | --- |
   | New | A new mod, contract, screen, or rule | Yes |
   | Changed | Different values, a different rule, a clearer screen | Yes |
   | Fixed | A bug that the player saw | Yes |
   | Internal | Tests, refactors, docs, tools, the version | No |

## 2. Choose the Version

Use semantic versioning. Recommend one version, and ask the user.

| Version | When |
| --- | --- |
| Patch (1.1.0 → 1.1.1) | Fixed and Internal changes only. |
| Minor (1.1.0 → 1.2.0) | One or more New or Changed items. |
| Major (1.x → 2.0.0) | Saved settings or the run do not work with the old version, or the game changes a lot. |

The branch name is `develop-v<version>`. If the branch has a different version in its name, offer to rename it. Do not rename a branch that is on the remote without approval.

## 3. Change the Version

Change the two places together:

- `config/version` in `project/project.godot`.
- `VERSION` in `project/scenes/common/game_state.gd`.

The title in `main.gd` reads the project setting. `task zip:web` reads the version from `project.godot`. Do not change the version in old notes, for example a playtest note in `docs/BACKLOG.md`.

## 4. Write the Release Note

Write the note for players, not for developers.

- Write only the New, Changed, and Fixed items.
- Use the words of the player and the names on the screen. Do not use the names in the code.
- Thank the players when a change comes from their feedback.
- An item that is not done yet goes in "Coming later" only if the user approves. It is a promise to the players.
- Write in English only. The devlog has no 繁體中文 note.
- Write in the first person singular ("I", "me"). One person makes the game. Do not write "we" or "us".

The devlog has a title and a text. The title is the name, the version, and the main change, for example `Payload Protocol 1.1.1: Arrival report fix`. Do not write "release" in the title. The text has no heading with the title.

Use this form for the text:

```md
<One sentence: what this version is.>

## New
## Changed
## Fixed
## Coming later

<A thank you.>
```

Leave out each empty heading.

Add the note to the Devlog section of `docs/itch.md`, under `### <version>`, with a `Title:` line and the text. Put the new version above the old versions.

If a New or Changed item makes the itch.io description wrong, update the Description sections of `docs/itch.md` too.

## 5. Check

1. Run `devbox run -- task fmt`.
2. Run `devbox run -- task check:quiet`. It must pass.
3. Run `devbox run -- task zip:web`. Make sure that `build/payload-protocol-web-v<version>.zip` exists.

## 6. Hand Over

Do not commit unless the user asks. Use conventional commits, for example `chore: bump version to 1.1.1` and `docs(itch): add the 1.1.1 devlog`.

Give the user this list, in zh-TW:

1. Commit and push the branch. Open a pull request to `main`.
2. After the merge, tag the merge commit with an annotated tag. Use the title of the pull request as the message: `git tag -a v<version> <commit> -m "Payload Protocol <version>: <title>"`. Then run `git push origin v<version>`. Do not use a lightweight tag: v1.0.0 and v1.1.0 are annotated. v1.1.1 is lightweight by mistake.
3. Upload the zip to the itch.io page. Replace the old zip. Mark it "This file will be played in the browser".
4. Post the release note as an itch.io devlog: the title and the text.
5. Make a GitHub release from the tag. The title is `Payload Protocol <version>`. The text is the same as the devlog.
