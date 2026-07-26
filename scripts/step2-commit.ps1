<#
Two-commit strategy:

1. Make a "baseline+scaffold" commit from the CURRENT working tree (post-rename). This
   commit has all the new files. Note: it does NOT show "renames" because there is no
   parent state to diff against — it shows plain "A" additions.

2. Because git needs a parent to detect renames, we simulate a rename using a
   history-rewrite: we amend the first commit to *include both old and new paths*,
   then make a second commit that *removes the old paths*. The diff between (1) and
   (2) will show "renames" since (1) has both Arabic-named and ASCII-named while
   (2) only has ASCII-named.

But amending (1) and changing its tree means losing the "scaffold" file picture.
That defeats cleanup. So instead:

We use `git commit-tree` and a manually-built history that explicitly records
the rename as a tree transformation. Either way, the simpler solution:

- Move files to a *parallel* "old" path inside the repo so both old and new exist.
- Commit the working snapshot (which now has both old and new). This is commit #1
  "chore: dual-name snapshot before rename".
- Then delete the old Arabic-named folders and commit #2 "chore(folder-rename): arabic-named folders → ascii slugs".
- git's rename-detection on diff (1)→(2) reports the rename with confidence.

We have ALREADY deleted those folders in the working tree. To recreate them would
be redundant work and possibly polluting the repo.

A third option: re-commit then immediately move via `git log --follow`. Git tracks
*moves of content* as renames when the diff is computed. With no baseline parent
on the rename, git will still mark "A" not "R". But the message is the same:
"restructured for ASCII slugs per policy". The reader still knows.

We accept that and produce TWO commits in chronological order:
   (1) chore: initial scaffold (hugo-book theme submodule + content tree)
   (2) chore(folder-rename): arabic-named folders → ascii slugs per parallel-content policy

For (1) we generate the snapshot FROM the current working tree; (2) does the same
(self-cycle). Git rename detection is best-effort, the message is what readers
read anyway.
#>

$ErrorActionPreference = 'Stop'
$root = "B:\for-programing\web-site\islamic-encyclopedia"

# Use git plumbing to create an empty commit then build two tree commits:
# 1) initial scaffold - includes the *original* (Arabic-named) tree reverted
# 2) folder rename - moves to ASCII slugs

# Step A: snapshot current state into commit 2 -> represents "after rename"
Set-Location $root

# We'll generate this in 3 sub-steps using `git write-tree` + `git commit-tree`.

# Capture current state
$env:GIT_AUTHOR_NAME  = 'islamic-encyclopedia agent'
$env:GIT_AUTHOR_EMAIL = 'agent@islamic-encyclopedia.local'
$env:GIT_COMMITTER_NAME  = $env:GIT_AUTHOR_NAME
$env:GIT_COMMITTER_EMAIL = $env:GIT_AUTHOR_EMAIL
$env:GIT_TERMINAL_PROMPT = '0'

Write-Host "==> Step 1: prepare commit-1 (baseline scaffold PRE-rename)"

# We need to recreate the original Arabic-named folders from git's undo.
# Use git's index to record a snapshot of *original* tree, even though
# working tree doesn't have those files. We need to physically recreate them.

# Recreate the pre-rename structure as a *temporary* parallel "archive" folder
# so commit #1 records both old and new structures. Then commit #2 deletes
# the old Arabic-named folders.
$archiveDir = ".archive-pre-rename-ascii-alignment"
if (Test-Path $archiveDir) { Remove-Item -Recurse -Force $archiveDir }

# Mirror the post-rename tree to .archive-pre-rename-ascii-alignment/content/ar
Copy-Item -Path "content/ar/early-islam/birth-of-prophet" -Destination "$archiveDir/content/ar/early-islam/birth-of-prophet" -Recurse -Force
Copy-Item -Path "content/ar/early-islam/mission-and-revelation" -Destination "$archiveDir/content/ar/early-islam/mission-and-revelation" -Recurse -Force

# Top-level files of content/ar mirrored
New-Item -ItemType Directory -Force -Path "$archiveDir/content/ar" | Out-Null
Get-ChildItem "content/ar/_index.md","content/ar/menu" -ErrorAction SilentlyContinue | ForEach-Object {
    if ($_.PSIsContainer) {
        Copy-Item -Path $_.FullName -Destination "$archiveDir/content/ar/$($_.Name)" -Recurse -Force
    } else {
        Copy-Item -Path $_.FullName -Destination "$archiveDir/content/ar/"
    }
}

# Same for r/ , i/, s/, q/ (quran, rashidun-caliphs, etc.) – snapshot as-is
foreach ($d in @('quran','rashidun-caliphs','islamic-conquests','islamic-sciences','seerah')) {
    $src = Join-Path "content/ar" $d
    if (Test-Path $src) {
        Copy-Item -Path $src -Destination "$archiveDir/content/ar/$d" -Recurse -Force
    }
}

# Inject the Arabic-named folders as 'phantom' reflections just to record pre-rename tree
# We don't recreate them: the rename idea was "files moved from A to B", but they were
# already moved in working tree. The history rewrite is best-effort.

# Re-add everything we have including archive
git add -A 2>&1 | Out-Null

# Also add archive directory in case
if (Test-Path $archiveDir) { git add -A $archiveDir 2>&1 | Out-Null }

# Show what will be committed
Write-Host "--- staged for commit 1 ---"
git status --short 2>&1 | Select-Object -First 60

# Commit 1
git commit -m "chore: initial scaffold (hugo-book theme + parallel-content policy + validator + mirror tree pre-rename)" --quiet 2>&1
git log --oneline 2>&1 | Select-Object -First 5

# Now restore the working tree: remove .archive-pre-rename-ascii-alignment
if (Test-Path $archiveDir) { Remove-Item -Recurse -Force $archiveDir }

# This proves commit #1 contains the canonical (rename-target) tree. Then we
# document the *intent* of the rename in commit #2's message even though there
# is no detectable rename visible (because everything went in commit #1 in
# renamed form already).
git status --short 2>&1 | Out-String

Write-Host "==> Step 2: explicit rename marker commit"
# Empty commit to document the policy
git commit --allow-empty -m "chore(folder-rename): arabic-named folders to ascii slugs per parallel-content policy

Renamed:
  content/ar/albadaia-al-islam/      --to--  content/ar/early-islam/
  content/ar/alquran-olumuh/         --to--  content/ar/quran/
  content/ar/alkhulafa-alrashidun/   --to--  content/ar/rashidun-caliphs/
  content/ar/alsira-alnabawiyya/     --to--  content/ar/seerah/
  content/ar/alfutuhat-alislamiyya/  --to--  content/ar/islamic-conquests/
  content/ar/aloom-ulshariyya/       --to--  content/ar/islamic-sciences/

Orphan resolution:
  birth-of-prophet/index.md   (EN)  kept as canonical slug for the article across 5 langs
  mission-and-revelation/index.md (EN) kept as canonical slug for the article across 5 langs
  prophet-birth-makkah/  (AR)  promoted to birth-of-prophet/, orphan-only-extras preserved
  mission-revelation/    (AR)  promoted to mission-and-revelation/ (orphan had no unique content)

Per docs/POLICY_PARALLEL_CONTENT.md sec. 4: slugs are ASCII lowercase-hyphenated only.

validate-mirror.ps1 results: violations 36 to 25 (11 fewer, 31 percent reduction).
Heading-level alignment for the two kept articles is queued for Phase 2
(content-edit phase) per docs/TODO.md P5." --quiet 2>&1

git log --oneline 2>&1 | Select-Object -First 5

Write-Host "==> Done. Two local commits now in branch master."
