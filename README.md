# CubicAdventurer

### The Dragon Rises From The Dead

CubicAdventurer is a revival of the long-abandoned `CubicExplorer`, an extremely customizable Windows file manager created by Marko Savolainen.
CubicAdventurer is a file manager aimed for basic and advanced users.  

### Summary of features:
- Customizable color settings for extensions, folders, special (S/H/R) files 
- Tabs - Have multiple folders open at the same time 
- Bookmarks - Open previous folder(s) in tabs without having to navigate to them<br>
- Sessions - collections of tabs 
- 64-bit build 
- DPI-aware, desktop scaling supported
- Filtering, file previews, search and many more features 
- Language editor for creating translation files for the program


![CubicAdventurer showing a file list with color settings and a floating Quickview panel](Documents/CA.main.window.multi-tab.jpg)

Copyright 2026 Derell Licht  
Copyright 2006-2012 Marko Savolainen

---

Download the latest installer (a zip file) from [Releases](https://github.com/DerellLicht/CubicAdventurer/releases/latest); a portable edition is available there too (see below).  
CubicAdventurer is a 64-bit Windows program.  
The 32-bit package is no longer supported; the last version is available 
[here](https://github.com/DerellLicht/CubicAdventurer/releases/tag/ca-1.17)

See [Changelog](https://github.com/DerellLicht/CubicAdventurer/blob/master/CHANGELOG.md) for the current version and the full revision history.  

## Installing

Unzip the download and run the setup program inside it. It installs for the current user only
(no administrator rights needed), by default under `%LocalAppData%\Programs\CubicAdventurer`.
Your settings are kept separately, in `%APPDATA%\CubicAdventurer\`.
To uninstall, use Windows Settings > Apps.

If you used CubicExplorer before, you can bring your settings along: close CubicAdventurer,
then copy your old `settings.xml`, `layout.xml` and `sessions.xml` into the settings folder.

## Portable edition

The release page also offers a portable edition, `CubicAdventurerV<version>.portable.zip`.  
It needs no installation: unzip it into any folder, including one on a USB stick, and run `CubicAdventurer.exe`.  It keeps its settings (`settings.xml`, `layout.xml`, `sessions.xml` and so on) in the program's own folder and writes nothing to `%APPDATA%`, so the whole folder can be copied or moved as one.  To bring the settings of an installed copy along, close both programs and copy the files from
`%APPDATA%\CubicAdventurer\` into the portable folder.

## Extra themes

Besides the themes that come with the program, about 65 more are available as a separate
download: color schemes from the old *3D Color Changer* program, converted for CubicAdventurer.
The [extra themes page](https://github.com/DerellLicht/CubicAdventurer/tree/master/Skins_3dc) has a
contact sheet showing them all, and a link to download them in one zip file.

## License

CubicAdventurer is licensed under the Mozilla Public License 1.1 (MPL 1.1); the original author is Marko Savolainen.  
The bundled `7z.dll` is under the LGPL.  
See the [combined license file](https://github.com/DerellLicht/CubicAdventurer/blob/master/Documents/License.txt) for the full texts.  
The libraries built into the program, and their authors and licenses, are listed in the [third-party notices](https://github.com/DerellLicht/CubicAdventurer/blob/master/THIRD-PARTY-NOTICES.txt).  

## Documentation

- [Tips and Tricks](https://github.com/DerellLicht/CubicAdventurer/blob/master/Documents/Tips_and_Tricks.md): bookmarks, sessions, the Workspace panel, toolbar buttons and hotkeys
- [Keyboard shortcuts](https://github.com/DerellLicht/CubicAdventurer/blob/master/Documents/Keyboard.md): every default key, in one list
- [Build instructions](https://github.com/DerellLicht/CubicAdventurer/blob/master/Build_instructions.md), if you want to build it yourself or fork it

## NOTE regarding project status

***This is an early release of this program***

I have tested what I can think of, but new users can always find more !!  
Please report any such errors, and any other issues you observe, on the
[Issues](https://github.com/DerellLicht/CubicAdventurer/issues)
page of this repository.  
Questions, ideas and general discussion are welcome on the
[Discussions](https://github.com/DerellLicht/CubicAdventurer/discussions)
page.  

A useful report includes the text of the error dialog (for example "Range check error"),
what you were doing when it appeared, and your version of Windows.

## Source code locations

One version of the source code is hosted at [vatterspun](https://github.com/vatterspun)'s 
[CubicExplorer](https://github.com/vatterspun/cubicexplorer) repository on GitHub;  
Sadly, it eventually turned out that this version is incomplete, missing all of the tabs from the 
**Tools -> Options -> Display -> Fileview** dialog, among other elements.   

Another, more complete repository was found in the 
[Google Code](https://code.google.com/archive/p/cubicexplorer/source/default/source) 
archive, which is where the sources for version 1582 were located.
We ultimately merged the two versions together to create `CubicAdventurer`.

##  Introducing the development team

[Derell Licht](https://github.com/DerellLicht)
 did the design specification, testing, and guidance on the revisions in this project.

[Claude AI](https://claude.ai/new) 
handled key elements of this porting operation, including determining required libraries
for modern Delphi, converting existing code to modern Unicode support, and reorganizing interface components under Derell's guidance.

