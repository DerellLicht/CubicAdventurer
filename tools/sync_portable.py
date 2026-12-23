# Claude: bring the committed copies in portable/ up to date.
#
# usage: python tools/sync_portable.py portable      (run from the repo root)
#
# portable/Skins and portable/Locale are made exact copies of Skins and Locale: new and changed
# files are copied, and files that exist only in portable/ are DELETED.  In portable/Documents
# only the files already there are refreshed (portable ships just some of Documents), plus the
# picture README.md shows.  Each change is printed.  The source folders are never changed.
import filecmp
import os
import shutil
import sys

README_IMAGE = "CA.main.window.multi-tab.jpg"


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
        changes += copy_if_changed(src, dst)

    return changes


# Claude: copy src over dst unless they already match; returns the number of files written (0 or 1)
def copy_if_changed(src, dst):
    existed = os.path.isfile(dst)
    if existed and filecmp.cmp(src, dst, shallow=False):
        return 0
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copy2(src, dst)
    print(("updated  " if existed else "added    ") + dst)
    return 1


# Claude: refresh the documents portable ships; returns the number of files written.
# A document with no twin in Documents is only reported, never deleted.
def sync_documents(dest):
    changes = 0
    for name in sorted(list_files(dest) | {README_IMAGE}):
        src = os.path.join("Documents", name)
        if os.path.isfile(src):
            changes += copy_if_changed(src, os.path.join(dest, name))
        else:
            print("WARNING: %s has no original in Documents -- left alone" % os.path.join(dest, name))
    return changes


# Claude: argv[1] is the portable folder.  Returns 1, touching nothing, if the sources do not
# look right, so running from the wrong folder cannot empty portable/.
def main(argv):
    if len(argv) != 2:
        print("usage: python tools/sync_portable.py portable")
        return 1
    portable = os.path.normpath(argv[1])
    has_skins = os.path.isdir("Skins") and any(n.endswith(".skn") for n in os.listdir("Skins"))
    if not (has_skins and os.path.isfile(os.path.join("Locale", "default.pot")) and os.path.isdir(portable)):
        print("ERROR: Skins, Locale or %s not found -- nothing changed" % portable)
        return 1

    changes = sync("Skins", os.path.join(portable, "Skins"))
    changes += sync("Locale", os.path.join(portable, "Locale"))
    changes += sync_documents(os.path.join(portable, "Documents"))
    if changes:
        print("%s: %d files changed -- remember to commit them" % (portable, changes))
    else:
        print(portable + " is already up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
