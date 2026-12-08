# Makefile for CubicAdventurer (GNU make, Windows).  Modeled on the dlGrep Makefile.
#
# The program itself is built in the Delphi IDE (Community Edition has no command-line
# compiler): File > Close All, git pull, Shift-F9.  Everything after that is here, and only
# needs CubicAdventurer.exe to exist and to carry the current version.
#
#   make version        show the version (the newest "## [x.yy]" header in CHANGELOG.md)
#   make sync-version   write that version into Source/CubicAdventurer.dproj (then rebuild in the IDE)
#   make check          check the project and the exe both carry the version
#   make installer      build the Inno Setup installer from the existing exe
#   make install        install silently with the setup that "make installer" built (builds nothing)
#   make dist           installer, zipped for upload
#   make portable       portable edition (no installer), zipped for upload; see Build_instructions.md
#   make sync-locale    make portable/Locale match Locale (make portable does it)
#   make check-portable check that the committed portable/ folder matches Skins, Locale and Documents
#   make skins-zip      zip the optional themes in Skins_3dc (release and update upload it)
#   make keyboard       rewrite Documents/Keyboard.md (and its portable copy) from the source files
#   make release        first release of this version: tag, push, create the GitHub release
#                       (release and update also save CubicAdventurer.map as map_files/CubicAdventurerVx.yy.map)
#   make update         refresh the release notes and uploaded zip of an existing release
#   make retag          move the tag to HEAD (solo repo only);  make re-release = retag + update
#   make clean          remove installer output
#   make help           list the targets

PYTHON   ?= python
ISCC     ?= D:/InnoSetup7/iscc.exe
GH_REPO  ?= DerellLicht/CubicAdventurer
APP      := CubicAdventurer
DPROJ    := Source/$(APP).dproj
EXE      := $(APP).exe
TAG_PREFIX ?= ca-

# The version lives only in CHANGELOG.md: the newest "## [x.yy]" header, for example 1.00.
VERSION := $(shell grep -E '^## \[[0-9]+\.[0-9]+\]' CHANGELOG.md | head -n 1 | grep -oE '[0-9]+\.[0-9]+')
ifeq ($(VERSION),)
$(error no "## [x.yy]" version header found in CHANGELOG.md)
endif
TAG       = $(TAG_PREFIX)$(VERSION)
SETUP     = installer/output/$(APP)V$(VERSION).setup.exe
SETUP_ZIP = installer/output/$(APP)V$(VERSION).setup.zip
# The portable edition is zipped from the portable/ folder, see "portable" below.
PORTABLE_DIR = portable
PORTABLE_ZIP = $(PORTABLE_DIR)/$(APP)V$(VERSION).portable.zip
# The optional themes (CA-126).  No version in the name, so the link in Skins_3dc/README.md,
# .../releases/latest/download/Skins_3dc.zip, always finds the newest release's copy.
SKINS_ZIP = installer/output/Skins_3dc.zip
# Claude: the linker map of the released exe is kept, renamed with the version, in this local folder
# (not in git), so a bug report that includes an error dialog can be matched to its map file.
MAP_FILE  = $(APP).map
MAP_DIR   = map_files
MAP_COPY  = $(MAP_DIR)/$(APP)V$(VERSION).map

.PHONY: skins-zip keyboard check-keyboard all version sync-version check check-exe installer install install_raw do_inst dist portable sync-locale check-portable stop save-map release update retag re-release check-clean sha256 clean help

all: help

help:
	@echo "make version        show the version from CHANGELOG.md ($(VERSION))"
	@echo "make sync-version   write it into $(DPROJ); then rebuild in the Delphi IDE"
	@echo "make check          check the project and $(EXE) carry $(VERSION)"
	@echo "make installer      build the installer ($(SETUP)) from the existing $(EXE)"
	@echo "make install        install the built setup silently (builds nothing)"
	@echo "make install_raw    install the built setup interactively"
	@echo "make dist           the installer, zipped for upload"
	@echo "make portable       the portable edition ($(PORTABLE_ZIP)), zipped for upload"
	@echo "make sync-locale    make portable/Locale match Locale (make portable does it)"
	@echo "make check-portable check portable/ matches Skins, Locale and Documents (make portable does it)"
	@echo "make release        first release of $(TAG): tag, push, GitHub release"
	@echo "make save-map       copy $(MAP_FILE) to $(MAP_COPY) (make release and update do it)"
	@echo "make update         refresh the notes and zip of an existing release"
	@echo "make retag          move $(TAG) to HEAD;  make re-release = retag + update"
	@echo "make skins-zip      zip the optional themes in Skins_3dc ($(SKINS_ZIP))"
	@echo "make keyboard       rewrite Documents/Keyboard.md from the source files"
	@echo "make clean          remove installer output"

version:
	@echo $(VERSION)

# the exe cannot be replaced while it is running; this stops it only if it is running
stop:
	@$(PYTHON) tools/stop_app.py $(APP)

# Copies the changelog version into the Delphi project.  The exe is not rebuilt here.
sync-version:
	@$(PYTHON) tools/version_tool.py sync $(VERSION) $(DPROJ)

# The project and the exe must both carry the changelog version, so an installer or a
# release can never package an exe from before a version bump.
check: check-exe
	@$(PYTHON) tools/version_tool.py check-dproj $(VERSION) $(DPROJ)

check-exe:
	@$(PYTHON) tools/version_tool.py check-exe $(VERSION) $(EXE)

# "clean" runs last among the prerequisites: if "check" fails (exe has the wrong version) make
# stops before anything is deleted.  This empties installer/output so files of an earlier
# version never pile up; dist, release and update all go through this rule.
installer: check check-keyboard stop clean
	"$(ISCC)" /Qp /DMyAppVersion=$(VERSION) installer/$(APP).iss

# Claude (CA-130): Documents/Keyboard.md lists the default keys, read from the actions in the
# .dfm files by tools/keyboard_doc.py (the keys that are not actions come from
# tools/keyboard_fixed.md).  "keyboard" rewrites it and the copy in portable/Documents; both
# still have to be committed.  "check-keyboard" changes nothing: it fails if the committed file
# no longer matches the source, so an installer never ships an out-of-date list.
keyboard:
	@$(PYTHON) tools/keyboard_doc.py
	cp Documents/Keyboard.md $(PORTABLE_DIR)/Documents/

check-keyboard:
	@$(PYTHON) tools/keyboard_doc.py --check

# Only runs the setup program that "make installer" already built; it does not build anything.
# Silent: no wizard and no questions (Setup closes a running CubicAdventurer itself).
install: stop
	@test -f "$(SETUP)" || { echo "$(SETUP) not found -- run 'make installer' first."; exit 1; }
	@if reg query "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\{6D3B8624-167A-4CCE-8A31-A0CFF8A41FAE}_is1" >/dev/null 2>&1; then \
		"$(SETUP)" /SILENT /SUPPRESSMSGBOXES /NORESTART; \
	else \
		echo "Not installed: running the interactive setup so you can choose the folder."; \
		"$(SETUP)"; \
	fi
	
# Only runs the setup program that "make installer" already built; it does not build anything.
# *Not* Silent: let me set destination folder, etc.
install_raw: stop
	@test -f "$(SETUP)" || { echo "$(SETUP) not found -- run 'make installer' first."; exit 1; }
	"$(SETUP)" 

do_inst: installer install

dist: installer
	zip -j $(SETUP_ZIP) $(SETUP)

# Claude (CA-126): the optional themes in Skins_3dc (each .skn with its .png, plus the contact
# sheet) zipped as one file, uploaded by "release" and "update" as its own download next to the
# installer; it is not part of the installer.  The old zip is deleted first, so a theme removed
# from the folder is not left behind in it.
skins-zip:
	@mkdir -p $(dir $(SKINS_ZIP))
	rm -f $(SKINS_ZIP)
	cd Skins_3dc && zip -q ../$(SKINS_ZIP) *.skn *.png contact_sheet.jpg

# The portable edition: the contents of the portable/ folder, zipped.  portable/ is in git: a
# clean installed program folder without the files that change with every version (and
# without 7z.dll, which is large), and with a settings.path that holds just ".\".  The exe,
# 7z.dll, README and CHANGELOG are copied in here, and .gitignore keeps them out of git.
# Claude: sync-locale first brings portable/Locale up to date; then check-portable makes
# sure the other committed copies have not fallen behind the repo.
# Settings files that a
# test run inside portable/ may have written are left out of the zip.  The zip is left in
# portable/ too; each run first deletes the zip files already there (and never packs them).
# Independent of "dist": it reads nothing from installer/output and writes nothing there.
portable: check sync-locale check-portable
	cp $(EXE) 7z.dll README.md CHANGELOG.md $(PORTABLE_DIR)/
	rm -f $(PORTABLE_DIR)/*.zip
	cd $(PORTABLE_DIR) && zip -r $(notdir $(PORTABLE_ZIP)) . -x 'unins*' settings.xml layout.xml sessions.xml bookmarks.xml perfolder.dat '*.zip'

# Claude: makes portable/Locale an exact copy of Locale; files only in portable/Locale are
# deleted.  The changes still have to be committed.
sync-locale:
	@$(PYTHON) tools/sync_locale.py Locale $(PORTABLE_DIR)/Locale

# portable/ holds copies of repo files, so it can fall behind.  Skins and Locale are shipped whole,
# so they are compared as folders.  The installer ships only some of Documents, so each file in
# portable/Documents is compared with its twin in Documents; the README's image must be there.
# Prints every difference, then fails.  Nothing is changed.
check-portable:
	@test -d $(PORTABLE_DIR) || { echo "$(PORTABLE_DIR)/ not found -- see 'Building the portable edition' in Build_instructions.md."; exit 1; }
	@ok=1; \
	diff -rq Skins $(PORTABLE_DIR)/Skins || { ok=0; echo "  fix: copy the changed files from Skins to $(PORTABLE_DIR)/Skins (delete any that are only in $(PORTABLE_DIR)/Skins)"; }; \
	diff -rq Locale $(PORTABLE_DIR)/Locale || { ok=0; echo "  fix: run 'make sync-locale'"; }; \
	for f in $(PORTABLE_DIR)/Documents/*; do \
		cmp -s "$$f" "Documents/$$(basename "$$f")" || { echo "$$f differs from Documents/$$(basename "$$f")"; echo "  fix: copy Documents/$$(basename "$$f") to $(PORTABLE_DIR)/Documents"; ok=0; }; \
	done; \
	test -f $(PORTABLE_DIR)/Documents/CA.display.example.jpg || { echo "$(PORTABLE_DIR)/Documents/CA.display.example.jpg is missing (README.md shows it)"; echo "  fix: copy it from Documents"; ok=0; }; \
	test $$ok = 1 || { echo "$(PORTABLE_DIR)/ is out of step with the repo.  Do each 'fix' above, commit the changes, then run this again."; exit 1; }

sha256:
	certutil -hashfile $(subst /,\,$(SETUP_ZIP)) SHA256

# Refuses to release from a tree with uncommitted changes, so the tag matches what was built.
check-clean:
	@if [ -n "$$(git status --porcelain)" ]; then \
		echo "ERROR: uncommitted changes present -- commit before releasing."; \
		git status --short; \
		exit 1; \
	fi

# Claude: copies $(MAP_FILE) to $(MAP_COPY).  "release" and "update" run it, so the map that matches
# a released exe is never forgotten.  If there is no map file (a Release build makes none) it does
# nothing, silently.  Run it by hand to redo it.
save-map:
	@if [ -f "$(MAP_FILE)" ]; then \
		mkdir -p $(MAP_DIR); \
		cp $(MAP_FILE) $(MAP_COPY); \
		echo Saved $(MAP_COPY); \
	fi

# Claude: release and update run check-portable first, before sync-locale can change anything,
# so they never go ahead while the committed portable/ folder is out of date.
# First release of a version: tag HEAD, push the tag, create the GitHub release with the notes
# from CHANGELOG.md and the zipped installer.  Fails at "git tag" if the tag already exists;
# use "make update" for that.  Needs the gh CLI, signed in.
release: check-portable check-clean dist portable skins-zip save-map stop
	@echo Preparing GitHub release $(TAG)...
	$(PYTHON) tools/release_notes.py $(VERSION) > temp_notes.md
	git tag $(TAG)
	git push origin $(TAG)
	gh release create $(TAG) $(SETUP_ZIP) $(PORTABLE_ZIP) $(SKINS_ZIP) --title "$(TAG)" --notes-file temp_notes.md -R $(GH_REPO)
	rm temp_notes.md
	@echo Release $(TAG) uploaded to GitHub!

# Refreshes an existing release: replaces the notes and (with --clobber) the uploaded zip; creates
# the release if it does not exist yet.  Does not move the tag; see "retag".
update: check-portable check-clean dist portable skins-zip save-map stop
	@echo Updating release $(TAG)...
	$(PYTHON) tools/release_notes.py $(VERSION) > temp_notes.md
	@if gh release view $(TAG) -R $(GH_REPO) >/dev/null 2>&1; then \
		echo "Release $(TAG) exists -- updating notes."; \
		gh release edit $(TAG) --notes-file temp_notes.md -R $(GH_REPO); \
	else \
		echo "Release $(TAG) not found -- creating it."; \
		gh release create $(TAG) --title "$(TAG)" --notes-file temp_notes.md -R $(GH_REPO); \
	fi
	rm temp_notes.md
	gh release upload $(TAG) $(SETUP_ZIP) $(PORTABLE_ZIP) $(SKINS_ZIP) --clobber -R $(GH_REPO)
	@echo Release $(TAG) assets and notes updated on GitHub!

# Recovery for "released, then committed more": force-moves the tag to HEAD and re-pushes.
# Solo repo only (force-pushing a moved tag is unsafe once anyone else has fetched it).
retag: check-clean
	@if git rev-parse $(TAG) >/dev/null 2>&1; then \
		echo "Retagging existing tag $(TAG)."; \
	else \
		echo "Note: $(TAG) does not exist yet -- this will be its first release."; \
	fi
	git tag -f $(TAG)
	git push origin $(TAG) --force

re-release: retag update
	@echo Release $(TAG) retagged and re-released.

clean:
	rm -rf installer/output
