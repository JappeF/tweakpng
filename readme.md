TweakPNG
========

A Windows application for viewing and editing the low-level chunk structure of PNG
image files.

This is a fork of [jsummers/tweakpng](https://github.com/jsummers/tweakpng)
([project homepage](https://entropymine.com/jason/tweakpng/)) by Jason Summers, with two
goals:

**Modern Windows 10/11 UI** - a dark-mode title bar, menu bar, chunk list, dialogs,
message boxes, and color picker, plus PerMonitorV2 DPI awareness, rounded corners, and a
Mica backdrop. Options > Theme switches between System default, Light and Dark.

**Quality-of-life features for AI-generated images** (Automatic1111, ComfyUI, NovelAI,
Civitai):

- **Auto-open parameters** - opening an image that has AI generation parameters pops
  up a viewer automatically (toggle in Options > Preferences). Works for PNG
  (`parameters`/`prompt` tEXt chunks), JPEG/WebP (EXIF UserComment) and MP4/MOV videos
  (ComfyUI SaveVideo and VideoHelperSuite metadata).
- **AI Generation Parameters viewer** (Edit > View AI Parameters) - splits the metadata
  into Prompt, Negative prompt and Settings, each with a Copy button (plus Copy All),
  next to a thumbnail. The borders between the boxes can be dragged. Settings include
  LoRAs, and for videos the real size, frame count and duration. **Show in Explorer**
  selects the file in Explorer, and **Save JSON** saves the ComfyUI graph so it can be
  loaded back into ComfyUI.
- **ComfyUI video workflows** - for MP4/MOV the settings also show the generation mode
  (reference/image/first-last frame/text to video) and the reference or first/last frame
  images that were used.
- **Browse a folder** - Prev/Next or the arrow keys step through the images and videos in
  the same folder; hold them to race through it. With the Folder Overview open they follow
  its sort order and search. Double-click the picture for a full-screen
  view you browse the same way, Esc to go back.
- **Culling renders** - S marks a file, Delete sends it to the Recycle Bin and moves on.
  Drag the picture to any app, drop files on the viewer, and right-click for everything else
  (open with, copy file/image/path/prompt, properties...).
- **Video playback** - videos play right in the viewer and full screen (click, Play or
  Space, looped). - and + step through your own list of speeds, and the sound follows like a
  tape: faster is higher, slower is lower. Step frames with , and . and save the frame as a
  PNG that keeps the video's prompt.
- **Folder Overview** (Tools menu, or the Folder Overview button / Ctrl+F in the viewer,
  which then keeps the row of the file you are viewing selected) - all images and videos of a
  folder in one list with date, seed, model, mode, duration and prompt, a search box
  (words, `"a phrase"`, `this|that`, `-word`, `seed:123`, `model:name`), optional thumbnails, sortable columns, a right-click menu (open, show in Explorer, copy path or prompt) and
  Export CSV. Check rows to mark them (kept per folder), then delete, copy or move them, or
  drag them to another app. Scans in the background and keeps an index, so a folder with 22,000 files
  opens in well under a second the second time. The folder is watched: a render that
  just finished shows up by itself. Options > Folder Indexes shows the indexes and deletes
  the ones you no longer need.
- **Read AI parameters from File** (Tools menu) - one-shot file picker that opens the
  parsed viewer without loading the file as a document.
- **Compare AI Parameters** (Tools menu) - shows what changed between two files: settings
  side by side and a word-level diff of the prompts.
- **Strip AI Metadata** (Edit menu) - removes prompt/seed/workflow/EXIF metadata so a file
  can be shared privately. PNG in place; JPEG, WebP and MP4/MOV as a cleaned copy.
- **Explorer menu** (Options > Preferences) - adds "View AI parameters" to the right-click
  menu of images and videos, which opens just the viewer.
- **Generator badge** - the status bar identifies A1111, ComfyUI, or NovelAI images
  (for PNG and for JPEG/WebP/MP4/MOV files).

Download
--------

Grab the latest prebuilt 64-bit Windows binary from the
[**Releases**](https://github.com/JappeF/tweakpng/releases/latest) page - no installer,
just run `tweakpng.exe`.

Screenshots
-----------

The main chunk view with the modern dark UI:

![Main window](docs/main.jpg)

The AI Generation Parameters viewer: prompt, negative prompt and settings with copy
buttons, the thumbnail, and Prev/Next to browse the folder:

![AI parameters viewer](docs/aiprompt.jpg)

The Folder Overview, with search, sortable columns and live updates:

![Folder Overview](docs/folder.jpg)

Full-screen view (double-click the thumbnail), browse with the arrow keys or the mouse wheel:

![Full-screen view](docs/fullscreen.jpg)

Editing a text chunk:

![Chunk editor](docs/imgedit.jpg)

The image viewer (F7):

![Image viewer](docs/viewer.jpg)

The images in the screenshots are the files in `samples/`.

Building
--------

Open `proj/vs2022/tweakpng.sln` in Visual Studio 2022 and build the `Release`/`x64`
configuration (output: `Release64/tweakpng.exe`).

The default build links `libpng` and `zlib`, expected as sibling directories of the
repository root. To build without third-party libraries, comment out the feature flags
in `twpng-config.h`. See `tweakpng-src.txt` for the full build matrix, and `CLAUDE.md`
for repository structure, dark-mode implementation notes, and the AI-image features.

Documentation
-------------

For usage instructions, see `tweakpng.txt`.

Original project web site: [entropymine.com/jason/tweakpng](https://entropymine.com/jason/tweakpng/)
