# reeot-res

The art and the texts of EdgeOfTimeRecomp's 2.0 update, and the build that makes its packages from them.

| Package | What is in it | Needs from your game |
| --- | --- | --- |
| `icons.pkz` | Buttons of Switch, PlayStation and Steam controllers, and keys | nothing |
| `fonts.pkz` | The letters of the game, 4 times as large, and the reminder icon | nothing |
| `suits.pkz` | The redrawn suits | `BaseGameplay` |
| `ui.pkz` | The windows that ask something, and notices | `Main` |
| `menu.pkz` | The pages of the options and of the mods, in five languages | `Main`, `Common` |
| `achievements.pkz` | The achievements page and its notice | `Main`, `WebOfSkills`, the list of achievements |

## Build

You need CMake 3.25 or newer and a C++ compiler, such as Visual Studio.

```powershell
git clone --recursive https://github.com/Graine25/reeot-res
cd reeot-res
cmake -B build -DREEOT_GAME_DATA="<folder of your game>"
cmake --build build --config Release
```

The packages are then in `build/packages`. CMake names those that it leaves out because something of the game is
missing. Without `REEOT_GAME_DATA` you get the first two.

The list of achievements comes from `Default.xex`. `rexglue init achievements` of the
[ReXGlue SDK](https://github.com/rexglue/rexglue-sdk) writes it. Name its folder with `-DREEOT_METADATA_DIR="<folder>"`.

To make only one package, add `--target reeot_res_icons`, or the name of another one.

## Try your changes

```powershell
cmake --install build --config Release --prefix "<folder of your game>"
```

That puts your packages into `reeot-fx` of the installed game. The next update of the game brings the official ones back.

## Where things are

| Folder | What |
| --- | --- |
| `controls/`, `suits/`, `fonts/`, `ui/`, `achievements/` | The art |
| `packages/*.manifest` | What goes into each package. [PKZLib](https://github.com/Graine25/PKZLib#making-packages) explains the entries |
| `packages/strings/` | The texts. What a translation leaves out stays English |
| `packages/buttons.txt` | The layout of the sheet with the buttons |
| `tools/*_icons.ps1`, `tools/color_wheel.ps1` | Draw the white icons and the color wheel in `packages/` |
| `app/`, `embed/` | The icon of the program, and what its installer shows |

The manifests, `buttons.txt` and, for the fonts, `CMakeLists.txt` name the pictures that are used. These are not: the
Specular, Glossiness and Height maps of the suits, the `.dds` files in `suits/` and right in `controls/mash_prompt/`, and
`controls/Reeot_Icons`.

The scripts start like this:

```powershell
powershell -ExecutionPolicy Bypass -File tools\mod_icons.ps1
```

A new package is a new manifest and its name in [CMakeLists.txt](CMakeLists.txt). The game also has to load it.

## Publish

The updater of the game gets `icons`, `fonts` and `suits` from the branch `reeot-fx`. The other three are in the program,
so players get those with its next version. They hold parts of the game: keep the ones that you build to yourself.

1. Raise the number in `packages/number.txt`, put the date below it, and build.
2. Get a copy of the branch and put the packages in. [tools/publish.ps1](tools/publish.ps1) also updates its list.

   ```powershell
   git clone --depth 1 -b reeot-fx https://github.com/Graine25/reeot-res <folder>
   powershell -ExecutionPolicy Bypass -File tools\publish.ps1 -Branch <folder>
   ```
3. Commit and push that copy.
