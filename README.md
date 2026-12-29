# rex-linear

`tickets` shows the Linear tickets assigned to you, grouped into In Progress, In Review, Todo and Backlog, in a terminal view built for [Rex](https://www.superlogical.com/rex). From that view you can read a ticket, create one, change its status, read its linked GitHub pull request (reviewers, checks, every comment with the code it's on, and the full diff), comment on the ticket or the PR, reply to review comments, review the PR, and copy the ticket as a prompt for a coding agent.

It's a single Python script with no dependencies beyond what macOS ships with.

## Requirements

- macOS, with the system `python3`
- [Rex](https://www.superlogical.com/rex), for the side pane and the cmd+i pop-up
- A Linear personal API key with write access, for changing statuses and commenting
- Optional: the [GitHub CLI](https://cli.github.com) (`gh`), signed in, for review requests, the pull request view and PR comments. It's found on your `PATH`, or in the usual Homebrew and Nix folders (`~/.nix-profile/bin`, `~/.local/state/nix/profile/bin`, `/etc/profiles/per-user/$USER/bin`, `/run/current-system/sw/bin`), since a Rex pane may start without your shell's `PATH`
- Optional: nvim, or any editor set in `$VISUAL` or `$EDITOR`, for writing comments

## Install

With Homebrew:

```sh
brew install kaboomtastic/tap/rex-linear
tickets shortcut
tickets login
```

Or from a clone, which installs to `~/.local/bin` and adds the shortcut for you:

```sh
git clone https://github.com/Kaboomtastic/rex-linear.git
cd rex-linear
./install.sh
tickets login
```

`tickets shortcut` adds the cmd+i shortcut to your Rex config (`~/.config/rex/init.lua`, or `$REX_CONFIG`), between `rex-linear: begin` and `rex-linear: end` markers. Run it again whenever you like; it only updates that block.

`tickets login` asks for a Linear API key (create one under Settings → Account → Security & access), checks it with Linear, and saves it in the macOS Keychain. You can set `LINEAR_API_KEY` instead.

## Updating

About once a day, the live view checks GitHub for a new release. When there is one, a line above the footer says so and how to update:

- Homebrew: `brew upgrade rex-linear`
- From a clone: `git pull`, then `./install.sh`

After updating, run `tickets shortcut` in case the Rex shortcut changed. Set `TICKETS_NO_UPDATE_CHECK=1` to turn the check off. It asks GitHub's public API for the latest release and sends nothing else.

## Commands

| Command | What it does |
|---|---|
| `tickets` | Print your tickets once |
| `tickets pane` | Open the live view in a Rex pane beside the current one |
| `tickets watch` | Run the live view in the current terminal |
| `tickets login` / `tickets logout` | Save or remove the Linear API key |
| `tickets shortcut` | Add or update the cmd+i shortcut in your Rex config |
| `tickets --version` | Show the installed version |

In Rex, cmd+i opens the live view in a floating pane. Press it again, or `q`, to close it.

## Keys in the live view

| Key | In the list | In an open ticket | In a pull request |
|---|---|---|---|
| `j` `k`, arrows | Move | Scroll | Move the cursor a line |
| `h` `l`, `w` `b`, `0` `$` | | | Move the cursor a character, a word, to the line's start or end |
| `gg` `G`, `Ctrl-d` `Ctrl-u` | First, last, half a page | Same | Same |
| Enter or `l` | Open the ticket | | |
| Esc or `h` | | Back to the list | Back (Esc only) |
| `g` | Open the linked PR | Open the linked PR | |
| `u` | Change the status | Change the status | |
| `c` | Create a ticket | Create a ticket | |
| `y` | | Copy as a prompt | |
| Tab | | | Switch between Comments and Diff |
| `n` `N` | | | Jump to the next or previous comment; in Diff, between files |
| `s` | | | In Diff, switch between unified and split |
| `R` | | | Review: approve, request changes or comment |
| `D` | | | Mark a draft ready for review, or back to draft |
| `M` | | | Merge an approved PR, or add it to the merge queue |
| `/` | Comment on the ticket | Comment on the ticket | Comment on the PR; in Diff, on the cursor's line |
| `?` | | | Reply to the comment the cursor is in |
| `r` | Refresh | Refresh | Reload the PR |
| `q` | Quit | Quit | Quit |

- **Review requests**, below the tickets, lists the open PRs where your review is requested, across all repos, newest activity first. They're the same PRs as GitHub's review requests page, team requests included. Enter or `g` opens one in the PR view, where `R` reviews it, and `/` on the row comments on it. A PR leaves the list once you've reviewed it.
- **My pull requests**, below Review requests, lists your own open PRs, newest activity first, leaving out archived repos. Each shows where it stands: queued, auto-merge, draft, conflicts, checks failed, changes requested, checks running, approved or in review. Enter or `g` opens one in the PR view.
- **`g`** opens the PR after a short pause, so `gg` still jumps to the top. With several linked PRs, you choose one first.
- **`c`** creates a ticket. Your editor opens: the first line is the title and the rest is the description. Then a form lets you change the team, status and assignee before you create it. The team starts as the selected ticket's, the status as Todo and the assignee as you. Enter on the title or description, or `e`, edits them again; Esc discards the ticket.
- **`u`** lists the team's statuses. Enter saves the change in Linear; Esc cancels.
- **The PR view** shows the PR's status, its reviewers and where each stands, its checks, its description, and every comment in time order. `?` on the description replies by quoting it. Inline review comments show the code they're on, with line numbers and added and removed lines in colour.
- **The cursor**: the PR view has a cursor you move like vim's: `h` `j` `k` `l`, `w` `b`, `0` `$`, `gg` `G`, `Ctrl-d` `Ctrl-u`. In Comments, the comment the cursor is in gets a bar down its left side, and `n` and `N` jump between comments. Esc goes back, since `h` moves left.
- **Line comments**: in Diff, `/` on a line of code comments on that line, and the footer says which line. In the split view, the half the cursor is in picks the old or new side. The confirm screen shows the line first. If the PR has changed since the diff loaded, GitHub may refuse the line; `r` reloads the diff.
- **Tab** switches the PR view between Comments and Diff, the PR's full diff with line numbers. Each keeps its own place.
- **`s`** in Diff shows the old and new code side by side, and again switches back. Panes narrower than 60 columns stay unified.
- **`R`** reviews the PR. Choose Approve, Request changes or Comment, then write the review's comment in your editor and confirm it like a comment. Approving without a comment is fine: save the file empty. GitHub doesn't let you approve or request changes on your own PR.
- **`D`** marks a draft PR ready for review, which notifies its reviewers, or turns an open PR back into a draft. It asks you to confirm first. The PR view's footer shows which one `D` will do.
- **`M`** merges an approved PR. If its base branch has a merge queue, it adds the PR to the queue; otherwise you choose one of the repo's merge methods, your usual one first. While required checks are still running, it offers to merge once they pass instead. The merge names the commit you were looking at, so GitHub refuses it if someone pushed since. A PR that isn't approved, is a draft, has conflicts or is already queued gets a note saying so.
- **`?`** replies to the comment the cursor is in. A reply to an inline review comment goes into its thread. GitHub doesn't thread conversation comments, so for those your editor opens with the comment quoted, and the reply posts as a new PR comment.
- **`/`** opens your editor. Save and quit to preview the comment, then Enter posts it, `e` edits it again and Esc discards it. Quitting without saving cancels.
- **`y`** copies the ticket's details, its branch, its linked PRs and its description, ready to paste into Claude Code or another agent.
- **Images** in ticket descriptions, PR descriptions and comments are drawn in the view, at their own size or shrunk to fit the pane. This needs a terminal with the kitty graphics protocol: Rex, Ghostty or kitty. Elsewhere, or while an image loads, it shows as `[image: …]`. Set `TICKETS_IMAGES=0` to turn images off, or `TICKETS_IMAGES=1` to try them in another terminal. Images other than PNG are converted with macOS's `sips`.

## Data and privacy

- The API key lives in the macOS Keychain, under the service name `tickets-cli-linear`. It is only sent to Linear.
- Once a day, the live view asks GitHub's public API for the latest release. Its answer is kept in `~/Library/Caches/tickets-cli/update.json`.
- The last ticket list is cached in `~/Library/Caches/tickets-cli/issues.json`, readable only by you, so the view opens instantly. `tickets logout` deletes it, with the other caches below. Review requests and your PRs are cached beside it, in `reviews.json` and `mine.json`.
- Images are downloaded when you open a ticket or PR that shows them. Images uploaded to Linear are fetched with your API key, which is sent only to `uploads.linear.app`. Images uploaded to GitHub, or committed to a repository, are fetched with `gh`'s token, which is sent only to `github.com` and GitHub's raw file host, `raw.githubusercontent.com`. Neither goes on to the storage those sites redirect to. Other images are fetched from their own site with no sign-in, as a browser would. They're saved in `~/Library/Caches/tickets-cli/images`, readable only by you, and deleted after 30 days unseen.
- Pull request details come from `gh`, using its own sign-in.
- Comment drafts are written to a private temporary file, which is deleted when the editor closes.
- While the cmd+i pop-up is open, it checks whether cmd and I are held down, to close when you let go. It reads nothing else from the keyboard.

## Releasing

`./scripts/release.sh 1.2.0` sets the version, tags it, publishes the GitHub release that installed copies check for, and updates the Homebrew formula in [Kaboomtastic/homebrew-tap](https://github.com/Kaboomtastic/homebrew-tap).

## License

MIT. See [LICENSE](LICENSE).
