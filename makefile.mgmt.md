This document will attempt to cover the various project management operations,
most of which are handled through `make` commands.

This requires a recent version of Gnu Make; I use the version that came with 
[Cygwin64](https://www.cygwin.com/)

## Managing version number

- the reference for the version number is `CHANGELOG.md`;  
The version and commit entries should be in this format:
```
## [V.vv] - YYYY-MM-DD
- log entry 1
- log entry 2

```
Whenever a new version section is entered here, run the following command to update related files:
`make sync-version`

You will then be prompted to rebuild the project in Delphi

## updating the portable distribution
There is a make command to verify that the `Locale`, `Skins`, `Documents` folders
in the `portable` folder tree match the base copies, to build the portable distribution.  
That command is: `make sync-portable`

## building the installer
This requires that the program be built in Delphi, and stored in the `.\64` folder

`make installer`

This will build the installer, using [Inno Setup 7](https://jrsoftware.org/inno-setup/downloads#v7a)
and the configuration file `installer/CubicAdventurer.iss`.  The installer will be placed in
`installer\output\CubicAdventurerVn.nn.setup.exe`

## installing the program locally

- to install it via the interactive installer GUI:  
`make install_raw`  
This will prompt for desired destination folder and some other options.

- to install it quietly, using previously-specified information:  
`make install`

## releasing a package to the repo
This operation expects these items to be set up:
- Version number and comments are in `CHANGELOG.md` in proper format
- Version number has been propagated from `CHANGELOG.md` to other locations via 
  `make sync-version`
- The application has been built in Delphi and is stored in `\64` folder

then: `make release`  

## updating a package that has already been released
This is used when a tag has already been created for this release (typically via previous `make release`),
but files need to be changed in this release.

`make update`

