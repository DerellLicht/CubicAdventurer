"""Make one language folder an exact copy of another.

usage: python tools/sync_locale.py Locale portable/Locale

The Makefile's "portable" target runs this so that portable/Locale matches Locale.  New and
changed files are copied; files and empty folders that exist only in the destination are
DELETED.  Each change is printed, and nothing is printed per file that already matches.
Files that match are not rewritten.  The source folder is never changed.
"""
import filecmp
import os
import shutil
import sys


def list_files(root):
    """Return the set of files under root, as paths relative to root (empty if root is missing)."""
    found = set()
    for folder, _dirs, names in os.walk(root):
        for name in names:
            found.add(os.path.relpath(os.path.join(folder, name), root))
    return found


def remove_empty_folders(root):
    """Delete every empty folder below root (not root itself), deepest first."""
    for folder, _dirs, _names in os.walk(root, topdown=False):
        if folder != root and not os.listdir(folder):
            os.rmdir(folder)
            print("removed folder  " + folder)


def sync(source, dest):
    """Make dest match source and return the number of files deleted, added or updated.

    Deletions come first, so a name that differs only in upper/lower case ends up spelled as
    in the source, even on Windows.
    """
    wanted = list_files(source)
    changes = 0

    for rel in sorted(list_files(dest) - wanted):
        path = os.path.join(dest, rel)
        os.remove(path)
        print("deleted  " + path)
        changes += 1
    remove_empty_folders(dest)

    for rel in sorted(wanted):
        src = os.path.join(source, rel)
        dst = os.path.join(dest, rel)
        existed = os.path.isfile(dst)
        if existed and filecmp.cmp(src, dst, shallow=False):
            continue
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(src, dst)
        print(("updated  " if existed else "added    ") + dst)
        changes += 1

    return changes


def main(argv):
    """Entry point: argv[1] is the source folder, argv[2] the folder to make match it.

    Returns 1 without touching anything if the source does not look like a Locale folder
    (it must hold default.pot), so a mistyped path cannot empty the destination.
    """
    if len(argv) != 3:
        print(__doc__)
        return 1

    source, dest = os.path.normpath(argv[1]), os.path.normpath(argv[2])
    if not os.path.isfile(os.path.join(source, "default.pot")):
        print("ERROR: " + source + " has no default.pot -- nothing changed")
        return 1

    changes = sync(source, dest)
    if changes:
        print("%s now matches %s (%d files changed)" % (dest, source, changes))
    else:
        print(dest + " already matches " + source)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
