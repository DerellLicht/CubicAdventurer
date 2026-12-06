# This document describes the procedures used in CubicAdventurer, to build the installer program, and handle releases and updates to the GitHub repository.

## Tools

- Gnu make  
I use version distributed with the [Cygwin](https://www.cygwin.com/) package

- Inno Setup 7  
I use [Inno Setup](https://jrsoftware.org/inno-setup) to build the installer package.  
It is a free (for non-commercial use) program with a long history behind it, is easy to configure, with many configuration options.

- Python
Python scripts are used for many tasks

## procedure

### version number management  
The primary source for the program version number is `CHANGELOG.md`.  
The entries should be maintained in a standard format, so that the various python scripts can parse  the fields successfully (version number is in V.vv format; using a different format would require modifying the Makefile, and possibly certain python scripts):
```
## [V.vv] - YYYY-MM-DD
- change description 1
- change description 2
```

*updating other version fields*  
When a new version number is entered in `CHANGELOG.md`, all other related version fields can be updated from it, by executing:  
`make sync-version`

### normal release operation 
This procedure is used when the package is being released to the GitHub project with a new version number:  
`make release`

This will perform the following tasks:
- Extract version number from `CHANGELOG.md`  
- build the installer program
- create a zip file containing the installer file
- build the zip file for the portable distribution
- push all the zip files to the releases folder, tagged with current version number

### update operation
This procedure is used to update the distributions on an already released and tagged package:  
`make update`

This will perform the same operations as `release`, except the tags will not be modified.

NOTE: if there are any pending commits when the `release` or `update` operations are executed, `make` will display an error message and exit.
