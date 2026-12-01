# Magic + ngspice on a Mac (VLSI project setup)

okay so the course slides only show how to install Magic on Linux or Windows. this gets it working on a Mac, set up for our course, and walks you through your first layout from zero. **you don't need to have used Magic or Terminal before.** just go top to bottom and don't skip steps.

time needed: ~25 min to install, ~20 min for your first layout + simulation.

---

## Before you start: the two files everyone mixes up

| File | For | What it is |
|---|---|---|
| `SCN6M_DEEP.09.tech27` | **Magic** (drawing the layout) | the rules of the chip: what layers exist and how small things can be. the installer handles it, **you don't need to touch it.** |
| `TSMC_180nm.txt` | **ngspice** (simulating) | how the transistors behave. **download it from Moodle**, you'll need it in step 6. |

basically: tech27 = how things look on the chip, TSMC_180nm = how the transistors behave.

---

## 1. Install (one time)

**What's Terminal?** it's an app where you type commands instead of clicking. open it with **cmd + space**, type `terminal`, press enter. a window with text opens. that's it.

> two things that confuse everyone in Terminal:
> - when it asks for your **password**, nothing shows up as you type, no dots, nothing. that's normal. type your Mac login password and press enter.
> - to **paste** into Terminal use cmd + V like normal.

### 1a. Install Homebrew (skip if you already have it)

Homebrew is a free tool that installs other tools. to check if you have it, paste this into Terminal and press enter:
```
brew --version
```
- if you see something like `Homebrew 4.x.x` → you have it, go to 1b.
- if you see `command not found` → go to [brew.sh](https://brew.sh), click the copy button next to the long command at the top, paste it in Terminal, press enter. it asks for your password, then "Press RETURN", press enter. it takes a few minutes.
  **at the very end it prints "Next steps" with 2–3 lines of commands. copy and run those too**, one at a time. people skip this and then nothing works. after that, close Terminal and open it again.

### 1b. Download this folder

on this GitHub page: green **Code** button → **Download ZIP**. open your Downloads folder and double-click the zip, you'll get a folder called `VLSI_Magic_MacOS-main`. (Safari sometimes unzips it for you, so you might already see the folder, that's fine.)

### 1c. Run the installer

in Terminal type `bash` and **one space** (don't press enter yet). then drag the file `install.sh` from the `VLSI_Magic_MacOS-main` folder onto the Terminal window. it fills in the path, so it looks something like:
```
bash /Users/yourname/Downloads/VLSI_Magic_MacOS-main/install.sh
```
now press enter. then:
- it may ask for your password (that's for XQuartz, the thing Magic draws its windows with)
- pop-ups might ask if Terminal can access your **Downloads** or **Desktop** folder → click **Allow** both times
- it takes about 10–15 min (it builds Magic from scratch). lots of text scrolls past, that's fine
- it's done when it says **`Done! Magic 8.3.709 is installed.`**
- if it stops with a red **ERROR** line, see [section 9](#9-if-something-goes-wrong)

### 1d. Log out and back in (only the first time)

Apple menu  → **Log Out**, then log back in. XQuartz needs this once, Magic won't open without it.

---

## 2. Open Magic

double-click **Magic** on your Desktop.

a Terminal window opens first. **leave it open** (you can minimise it). it's what runs Magic, and closing it quits Magic without saving.

then Magic's windows open:
- the **layout window** (black background): where you draw
- the **console window** (white, text): where you type commands. **it often hides behind the layout window**, drag the layout window aside if you can't see it
- on the right side of the layout window there's a column of coloured squares, those are the **layers** (the toolbar)

your work is saved in a folder called **magic-work** in your home folder (Finder → Go menu → Home → magic-work).

---

## 3. Your first layout: an inverter, step by step

we'll build an inverter (input A, output Y) by typing commands, so it's exactly right the first time. once you see how it works, drawing with the mouse ([section 7](#7-drawing-with-the-mouse)) makes way more sense.

**how to do each step:** copy the line, click inside the **console** window, paste with **ctrl + V** (control, not command, Magic is an old Linux app), press enter. if pasting doesn't work, just type it. after each step you'll see new colour appear in the layout window. press **v** with the mouse over the layout window anytime to fit everything on screen.

each line does two things: `box` sets a rectangle (in λ, the grid unit, 1 λ = 0.09 µm), and `paint` fills it with a layer.

```
load inverter
```
starts a new layout called inverter.

| Step | Paste this | What it is |
|---|---|---|
| 1 | `box -8 -5 17 24; paint nwell` | the **n-well**: a region where the PMOS transistor lives |
| 2 | `box -1 2 11 10; paint pdif` | **p-diffusion**: the PMOS's source and drain |
| 3 | `box -1 -17 11 -13; paint ndif` | **n-diffusion**: the NMOS's source and drain |
| 4 | `box 4 -20 6 13; paint poly` | **polysilicon**: the gate. where it crosses the diffusions, Magic makes the two transistors automatically (L = 2λ) |
| 5 | `box -1 2 3 10; paint pdc` | contact from metal down to the PMOS source |
| 6 | `box 7 2 11 10; paint pdc` | contact to the PMOS drain |
| 7 | `box -1 -17 3 -13; paint ndc` | contact to the NMOS source |
| 8 | `box 7 -17 11 -13; paint ndc` | contact to the NMOS drain |
| 9 | `box 0 -10 4 -6; paint pc` | contact from metal to the gate (poly), this is where the input goes in |
| 10 | `box 6 16 10 20; paint nsc` | **n-well contact**: ties the n-well to Vdd. the slides skip this, but without it the PMOS isn't connected properly |
| 11 | `box -8 16 17 20; paint m1` | **metal 1** strip on top: the Vdd line |
| 12 | `box -1 10 3 16; paint m1` | connects the PMOS source to Vdd |
| 13 | `box 7 -13 11 2; paint m1` | connects both drains together, that's the output |
| 14 | `box 7 -10 20 -6; paint m1` | output wire going right |
| 15 | `box -10 -10 0 -6; paint m1` | input wire going left |
| 16 | `box -1 -21 3 -17; paint m1` | connects the NMOS source to GND |
| 17 | `box -8 -25 17 -21; paint m1` | metal strip at the bottom: the GND line |

now name the pins (labels). these names become the node names in ngspice:

| Step | Paste this |
|---|---|
| 18 | `box -9 -8 -9 -8; label A` |
| 19 | `box 19 -8 19 -8; label Y` |
| 20 | `box 0 18 0 18; label Vdd` |
| 21 | `box 0 -23 0 -23; label GND` |

**in a hurry?** here are all the steps in one block. click the copy button at its top right, paste it into the console in one go, and press enter. (doing it step by step is better for actually learning what each layer is.)

```
load inverter
box -8 -5 17 24; paint nwell
box -1 2 11 10; paint pdif
box -1 -17 11 -13; paint ndif
box 4 -20 6 13; paint poly
box -1 2 3 10; paint pdc
box 7 2 11 10; paint pdc
box -1 -17 3 -13; paint ndc
box 7 -17 11 -13; paint ndc
box 0 -10 4 -6; paint pc
box 6 16 10 20; paint nsc
box -8 16 17 20; paint m1
box -1 10 3 16; paint m1
box 7 -13 11 2; paint m1
box 7 -10 20 -6; paint m1
box -10 -10 0 -6; paint m1
box -1 -21 3 -17; paint m1
box -8 -25 17 -21; paint m1
box -9 -8 -9 -8; label A
box 19 -8 19 -8; label Y
box 0 18 0 18; label Vdd
box 0 -23 0 -23; label GND
```

---

## 4. Check for errors and save

**DRC** (design rule check) means Magic checking that nothing is too thin or too close together. it checks as you draw: errors show up as **white dots**.

paste:
```
drc check; drc count
```
it should say `Total DRC errors found: 0`. if it's more than 0, you probably mistyped a line; press **u** (mouse over the layout window) to undo, or redo the step.

save:
```
save inverter
```

---

## 5. Get the netlist for ngspice

paste:
```
spiceout
```
it prints `Wrote .../magic-work/inverter.spice`. that file is your transistors + all the parasitic capacitances Magic found.

**always use `spiceout`, not the `extract all` + `ext2spice` from the slides.** with this Magic version plain `ext2spice` makes a file ngspice either rejects, or (worse) accepts but gives delays ~15% too fast without any warning. `spiceout` fixes that and renames the transistors to `CMOSP`/`CMOSN` so they match `TSMC_180nm.txt`.

---

## 6. Simulate it

1. put `TSMC_180nm.txt` (from Moodle) into the **magic-work** folder (Finder → Go → Home → magic-work, drag it in). the installer already put a ready-made test file there, `inverter_test.cir`.
2. open a **new** Terminal window and paste these two lines, pressing enter after each:
   ```
   cd ~/magic-work
   ngspice inverter_test.cir
   ```
3. a plot window opens with the input A and output Y. in Terminal you'll see numbers like:
   ```
   tphl  =  6.1e-11     <- high-to-low delay, ~61 ps
   tplh  =  7.6e-11     <- low-to-high delay, ~76 ps
   pavg  =  2.1e-06     <- average power, ~2.1 µW
   ```
   if you get those (roughly), **everything works**. type `quit` and press enter to close ngspice.

open `inverter_test.cir` to see how it works, it's commented. for your report, change `YourName-RollNo-Q-part` to your details (the course wants that title on every plot).

**editing .cir files:** use VS Code if you have it. if you use TextEdit, first turn off Edit → Substitutions → **Smart Quotes**, otherwise it turns `'` and `"` into curly quotes and ngspice breaks.

---

## 7. Drawing with the mouse

now that you know what each layer is, this is how you'll actually draw:

1. **click** where you want the bottom-left corner of a rectangle, **right-click** (two-finger click) where you want the top-right corner. that white rectangle is "the box"
2. move the mouse over a layer in the toolbar on the right and press **p** to paint it into the box (or **e** to erase it)
3. or type `paint ndif` (etc.) in the console like before

the slides say "click with the scroll wheel" to paint, Macs don't have that, so use **p** on the toolbar, or **option + click** which acts as the scroll-wheel click.

**keys** (mouse pointer must be over the layout window or they do nothing). the slides are from an older Magic, a few are different:

| Key | Does |
|---|---|
| **z** / **Z** | zoom **out** / zoom **in** (slides have this the other way round) |
| **v** | fit everything on screen |
| arrow keys | move around |
| **g** | grid on/off |
| **u** / **U** | undo / redo (slides say r is redo, it's not, **r rotates**) |
| **s** | select what's under the mouse |
| **m** / **c** / **d** | move / copy / delete what's selected |
| **?** | why is there a DRC error here (slides say y) |
| **h** | shows the full cheat sheet in the console |

full list: [`CHEATSHEET.txt`](CHEATSHEET.txt).

layer names in this tech file: `nwell`, `pdif`, `ndif`, `poly`, `pdc`, `ndc`, `pc`, `nsc`, `m1`, `m2`, `m2c` (via from m1 to m2). longer forms like `ndiff`/`pdiff` work too.

---

## 8. For the actual project

- **typing commands:** in the **console** window, type them as-is (`save dff`). in the **layout** window, press `:` first, then type (`:save dff`). the slides mix these up, a `:` in the console gives "invalid command name".
- **make each block its own file** (`load dff` to start, `save dff`), label its pins, and run `spiceout` + simulate it on its own first.
- **put blocks together:** in a new layout, type `getcell inverter` to place a copy of inverter.mag, and connect them with metal. press **x** over a placed block to see inside it.
- **label the pins again in the top layout** (Vdd, GND, inputs, outputs) on the metal you connected. labels inside a placed block show up in the netlist as `inverter_0/Vdd` and so on. if your test file drives `Vdd` but the top layout has no `Vdd` label, your circuit isn't actually powered, and ngspice doesn't warn you.
- **check the netlist each time:** open the .spice file. a transistor line looks like `M1001 Y A Vdd Vdd CMOSP w=0.72u ...`, the 4th name (right before CMOSP/CMOSN) is the body. for PMOS it must be `Vdd`. if it's something weird like `w_n6_n6#`, you forgot the n-well contact (`nsc`, step 10).
- **label names must match your test file exactly.** if you label `vdd` in one block and `VDD1` in another, they're different nodes and nothing warns you.
- **load inverter:** each sum output has to drive an inverter of Wp/Wn = 20λ/10λ, L = 2λ. easiest is to actually draw it on each output so its capacitance is extracted too.
- **measuring:** copy the `.meas` lines from `inverter_test.cir` and change `A`/`Y` to your signals (e.g. C0 and the slowest sum bit for the critical path).

---

## 9. If something goes wrong

| Problem | Fix |
|---|---|
| `brew: command not found` | Homebrew isn't installed, or you skipped its "Next steps" lines. redo step 1a, then close Terminal and open a new one. |
| installer stops with a red ERROR | copy the last ~30 lines of Terminal and send them to whoever sent you this. |
| `magic: command not found` | close Terminal and open a new one. or just use the Desktop icon. |
| no Magic icon on the Desktop | you clicked "Don't Allow" on the Desktop pop-up. it's in your home folder instead (Finder → Go → Home → `Magic.command`). |
| Magic opens but no layout window / "couldn't connect to display" | you didn't log out and back in after installing (step 1d). still stuck? open XQuartz yourself (Finder → Applications → Utilities → XQuartz) and try again. |
| can't find the console window | it's behind the layout window. move the layout window aside. |
| Magic suddenly closed | you probably closed the Terminal window that opened with it. leave that one open. |
| `ngspice: command not found` | close Terminal and open a new one. still there? paste `eval "$(/opt/homebrew/bin/brew shellenv)"` and try again. |
| "Operation not permitted" when running the installer | you clicked "Don't Allow" on the Downloads pop-up. System Settings → Privacy & Security → Files and Folders → Terminal → turn on Downloads, then run it again. |
| "invalid command name" with a `:` | in the console, type commands without the `:`. |
| keys do nothing | the mouse pointer has to be over the layout window. |
| paste doesn't work in the console | use **ctrl + V**, not cmd + V. or just type the line. |
| option + click does nothing | XQuartz menu → Settings → Input → tick "Emulate three button mouse". quit XQuartz and open Magic again. |
| white dots everywhere | DRC errors. put the box around them and press **?** to see why. |
| ngspice: "unknown model pfet" / "unknown parameter (\*)" | you used plain `ext2spice`. type `spiceout` in Magic instead. |
| ngspice: can't find `TSMC_180nm.txt` | it has to be in the same folder as the .cir file (magic-work). |
| ngspice: "instance vgnd is a shorted VSRC" | delete your GND voltage source. ngspice already knows `gnd` is ground. |
| cmd + Q closed everything | cmd + Q quits XQuartz and Magic with it. save often (`save name`). to quit Magic properly, type `quit` in the console. |
| Options → Tech Manager doesn't say "scmos 2001a" | you started Magic in a folder with someone else's `.magicrc` file. use the Desktop icon. |

---

## Uninstall

paste in Terminal:
```
bash ~/.local/magic/share/magic-easy/uninstall.sh
```
your layouts in magic-work are kept.

**what the installer changes on your Mac, so you know:** builds Magic (and the Tcl/Tk it runs on) into a hidden folder `~/.local/magic`, installs gnu-sed, ngspice (and XQuartz if needed) with Homebrew, adds Homebrew's PATH line to `~/.zprofile` if it's missing, turns on XQuartz's "three button mouse" setting, writes a settings file `~/.magicrc` (an old one is backed up first), makes the `magic-work` folder with a test file, puts a Magic icon on your Desktop, and adds one line to `~/.zshrc` so Terminal can find Magic.
