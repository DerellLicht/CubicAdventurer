# Porting CubicAdventurer to Lazarus

## You

What I would like you to do now, is put together a porting plan for porting existing Delphi-based CubicAdventurer, to Lazarus... lay out the steps involved, research the library requirements, and document some alternatives for handling libraries that were available for Delphi but are not available for Lazarus.  Consider what obstacles we might have to deal with in the conversion.

NOTE: this is a specification step *only*, don't start writing code...

background: one potential user on Reddit has already asked about porting it to Lazarus.

## Claude

I'll inventory what the CubicAdventurer source depends on, research Lazarus equivalents for each library, and write the plan as a spec document with no code.

Still on the research step: I've counted how much of the source depends on each library and checked what Lazarus offers. Next I'm looking at how deeply the toolbar, docking and shell code is used.

The porting plan is written as `Lazarus_port_plan.md`, and the main finding is that this would be a rewrite of the user interface layer, not a recompile. Nothing was compiled and no code was written, as you asked. I sent the file twice by mistake; the second copy is the corrected one. The first had two sentences that guessed at your preferences.

Measured on `master`, outside `Source/Components`: 148 units, about 83,000 lines and 50 forms. Three libraries carry most of the program and have no Lazarus equivalent:

- **Mustangpeak shell tools and list view:** these give the file list and folder tree their Windows shell items ("This PC", Recycle Bin, shell context menus). I found no Lazarus port. Lazarus's own shell controls work on plain paths and can't show those items. **This is the hardest part.**
- **SpTBXLib / Toolbar2000:** toolbars, menus, tabs and skins, used in 61 units. The code refers to `TSpTBXItem` 418 times. There is nothing comparable in Lazarus.
- **JVCL docking:** the dockable panels and `layout.xml`. Lazarus's AnchorDocking is the replacement, but it works differently, so `layout.xml` is rewritten, not ported.

Several libraries are easy or already covered:

- **SynEdit:** native in Lazarus.
- **Graphics32:** supported on Lazarus since version 1.9.
- **XML:** `fcl-xml` is Free Pascal's own library.
- **PNG:** handled natively by Lazarus.
- **Virtual Treeview:** a maintained Lazarus fork exists, but it trails upstream.

The plan covers each library's options, a ranked risk list, and eight phases starting with a Phase 0 of throwaway spikes to test the three hard problems. It also lists removal candidates such as the media player, plugins, archive panel and skins, and ends with six questions for you.

Questions for you:
- What exactly did the Reddit user ask for? A Windows-only Lazarus build gives a free toolchain and 64-bit Windows. Linux or macOS would be a different program, since CubicAdventurer is a Windows shell browser.
- Is a Windows-only first version acceptable? I recommend yes, on a separate branch.

Claims in the file are marked as verified, recalled or open. Several web pages (the Lazarus wiki, the 7-zip wrapper page) couldn't be read this session, so those items are marked open.

Files are in the working directory:
- `Lazarus_port_plan.md`

## You

He was not that specific, it was more a passing request of why I didn't use Lazarus.  I answered with the point that the project uses third-party libraries that are not available for Lazarus; that will probably be the end of that thread, but it *did* get me thinking about the issue again... my main thought at this point, is that building with Lazarus instead of Delphi *would* reduce the barriers to entry for anyone else wanting to try to build it...

BTW, the version of Lazarus that I have installed, is the 32-bit compiler, though I *could* install the 64-bit tools as well.  However, I don't consider 64-bit builds to be a high priority; most of my programs are 32-bit and work fine on Windows 10 and 11.

As for OS support, I have no intention of trying to support any OS other than Windows... However, anyone else is free to fork the code and try their own builds... which brings us back to the first item in this post...

## Claude

Your reasoning holds, but only partly. Lazarus would lower the barrier in some ways and leave the biggest ones in place.

**Where Lazarus would help:**
- It is free with no Community Edition restrictions.
- `lazbuild` works from the command line, so `make` could build the exe, which the Delphi edition forbids.
- Library setup would be shorter. Today it means GetIt installs, a manual JCL and JVCL build, the Toolbar2000 patch step and several Git clones.

**Where it wouldn't:** the libraries are what make the program what it is. To build on Lazarus, the toolbars, shell list view and docking would have to be replaced or rewritten. The result would be a different program with the same name. A newcomer would then have two code bases to understand instead of one, and a Delphi-only person would have a harder time.

If the goal is to lower the barrier for someone trying to build it, cheaper steps inside Delphi might do more:
- Turn the `[CONFIRM]` items in `Build_instructions.md` into confirmed steps.
- Write a Python helper that checks the library paths and reports which package is missing.

That would be the first step I'd try.

Win32-only is fine. The 32-bit Lazarus you have installed would be enough, so Win64 drops out of the plan's goals. I'd also drop the 64-bit "bonus" wording from the document. I'd leave the other items as they are.

The Reddit thread is one passing question so far. I'd file the plan and wait to see whether anyone actually tries to build it. If someone does and gets stuck on libraries, that tells you which barrier matters. If you want the idea kept alive meanwhile, Phase 0 alone costs a few days and would tell you whether the shell layer is feasible.

Do you want me to update the plan (Win32 only, 64-bit as a non-goal) and commit it to the repo, or keep it as a note for now? I haven't saved it anywhere yet.

## You

Go ahead and update the plan, but don't commit at this point... also, update the build document as you reflected above.

My thought was, if we *did* pursue this alternate path, I would fork the existing CA, give it a slightly different name, and build there; so the two code bases would remain completely independent, no merged code or documents...

## Claude

Checking the newest Graphics32 package folder, then I'll edit both documents.

Both documents are updated and nothing is committed or pushed. They sit uncommitted in my clone here, so to use the build document, replace your copy with the version I sent.

**`Lazarus_port_plan.md`**
- Your decisions are now recorded: Windows only, 32-bit only (Win64 is a non-goal), and an independent fork under a different name with no shared code or documents.
- The "one tree or a branch" question is gone. Phase 1 is now "fork and rename". It keeps the MPL headers and the credit to Marko, and nothing in the Delphi tree changes for the port.
- The summary now states the goal as lowering the barrier to building. It also notes the limit: Lazarus removes the Community Edition restrictions, but you would still need the Virtual Treeview fork, Graphics32 and replacements for the three missing libraries.
- The Reddit user is no longer treated as the driver; contacting them is optional.
- Five questions remain open, mainly the new name, whether to keep the settings file formats, and which features can be dropped.

**`Build_instructions.md`**
- **Package locations:** the two `[CONFIRM packages]` markers are replaced with package locations. Graphics32 uses `Source\Packages\D11 and later`, and PngComponents uses `Packages` (runtime and design-time packages). I read these from the two repositories, not from your machine, so the doc says the exact files used for the first release weren't recorded.
- **Design package:** `CE_Design` is not referenced by `CubicAdventurer.dproj`, and the exe compiles the toolbar units from source. The doc now says building the exe should not need it. I kept a **[CONFIRM]** on that, since I haven't tried it on a machine without the package. You could test it by building after removing the package from the IDE.
- **New section:** a short "Other compilers (Lazarus)" section explains why it can't be built with Lazarus (three libraries have no Lazarus version) and that forks are welcome. That is the answer the Reddit user got, now written down. It makes no mention of your own fork plan.

I did not write the Python library-path checker I mentioned earlier, since you only asked for the documents. Say so if you want it.

Files are in the working directory:
- `Lazarus_port_plan.md`
- `Build_instructions.md`

## You

Why don't you do this?  
Go ahead and connect to my repo with push authority; go ahead and push the revised build instructions.  While you are there, update ISSUES.md to clear CA-058 ; I've been doing alot of downloads in past couple of days, and CA has been updating just fine, regardless of whether `Downloads` is the currently-viewed folder; so that ticket can be released.

## Claude

I'll attach the repo with push access, then apply the Build_instructions change and close CA-058.

The push to `master` is done (commit `06fb7cf`, confirmed with `git ls-remote`). It changes only documents, so there is nothing to compile.

**What changed**
- **`ISSUES.md`:** the CA-058 ticket (file view auto-update) is removed, "Checks still owed" now says "(none at the moment)", and the date is 2026-11-04. I left the "highest used" line at CA-065.
- **`HISTORY.md`:** the CA-058 entry moved to a new `## 2026-11-04` section at the top, since that is the day it closed. The "Still listed in `ISSUES.md`" sentence is gone and your confirmation is recorded in its place. Its Opened line now reads "Opened 2026-10-30 (formerly CA-011), closed 2026-11-04 (1.00)", with the fix date and version noted after it. The entry's body is unchanged.
- **`Build_instructions.md`:** the revised build document, as described in my last message.

**Not pushed:** `Lazarus_port_plan.md` is still only in my working copy. The repo isn't its home, so say where you want it filed, or I can leave it as a note.

I haven't updated my own handoff notes yet. They still say CA-058 is waiting on your confirmation and list the Lazarus conclusions nowhere. I'll fix that when this chat winds down, unless you'd rather I do it now.

## You

For now, I'll keep the Lazarus document, as well as a copy of this chat, in `dev_notes`, which is an uncommitted documents that are just for my reference.

## Claude

That works, and nothing else is needed from me on the plan.

The copy to save is `Lazarus_port_plan.md`, the second version I sent, the one with the Win32-only and independent-fork decisions. The earlier copy, from before the update, is outdated.

When you're about to close this chat, tell me and I'll update my handoff notes. They need the CA-058 closure, the `HISTORY.md` change and a short note that a Lazarus port was looked at and parked. Sending the full file costs a large write, so I'd rather do it once at the end.

## You

go ahead and update, I am done with this discussion for now.
Thank you again for your support!!

## Claude

My handoff notes are updated and saved to the project. Nothing in the repo changed this time.

- **CA-058:** noted as confirmed on 2026-11-04 and closed in commit `06fb7cf`. I removed the old "leave it in Checks still owed until he says so" instructions.
- **Lazarus:** a new section records your decisions (Windows only, 32-bit only, an independent fork under a different name if you ever do it). It also holds the key findings and the three blocking libraries, and says the plan is in your `dev_notes` folder, not the repo or the project. It is marked parked, so a future chat won't raise it unless you do.
- **Working-style notes:** four items. "Specification only" means no code, you keep your own notes in `dev_notes`, you think aloud before deciding, and I shouldn't build on a guess about what a requester wants.
- **Practical notes:** a few small ones. For example, when the clone already holds edits, push from it instead of re-cloning. Some web pages couldn't be read this session. I also added a lesson to check that an edit script really applied before sending the file.

Thank you for the kind words. Good luck with the Reddit thread, and with the downloads and daily use of CA.
