# UI tests

These tests start the real program, click and type in it with the real mouse and keyboard, and
check what it shows. They need a desktop nobody else is using, so they run in a Windows VM.

```powershell
pwsh tests\ui\run.ps1                  # build in the VM and run everything (about 3 minutes)
pwsh tests\ui\run.ps1 search,thumbs    # only these
pwsh tests\ui\run.ps1 -NoBuild         # with the program that is there
```

Each check prints PASS or FAIL; the exit code is the number of failures. The log and some
screenshots are copied to `%TEMP%\tweakpng-ui` (or `-Out`).

| Test | Checks |
|---|---|
| `select` | selecting and marking in the Folder Overview during a search |
| `browse` | Prev/Next follow the overview's sort order, search and marks; Delete |
| `search` | the search syntax |
| `thumbs` | thumbnails show the right picture after sorting, scrolling and searching |
| `scan` | a first scan of 4000 files: all listed at once, details follow |
| `video` | playback, pause, frame step, full screen (skipped without videos) |

The images are made by the tests, with known parameters (`New-Data` in `lib.ps1`).

## What the VM needs

- Windows 11, logged on, at least 1460 x 900, US keyboard layout, 3D acceleration on.
- OpenSSH server with a key (`-Key`, `-Login` and `-Port` of `run.ps1`, or change the defaults).
- `C:\src\build-tweakpng.ps1`, which copies this repo to `C:\src\tweakpng`, builds it as x64
  Release and prints `BUILD OK`.
- For the video test: a few .mp4 files in `C:\test\testmovies`.

The tests reset the sort order and thumbnail setting of TweakPNG, delete its marks and write to
`C:\test`. Don't run them on a PC where you use the program yourself.
