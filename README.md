# Magic + ngspice on a Mac

this sets up **Magic** (for drawing chip layouts) and **ngspice** (for simulating them) on a Mac, ready for our VLSI course. works on M-series and Intel Macs. you don't need to have used Magic or Terminal before, just go top to bottom.

---

## 1. Install (one time, ~25 min)

**Terminal** is an app where you type commands. open it with **cmd + space**, type `terminal`, press enter.
when it asks for your **password**, nothing shows up as you type. that's normal, type it and press enter.

### a. Homebrew

paste this into Terminal and press enter:
```
brew --version
```
- shows `Homebrew 4.x.x` → you have it, go to **b**.
- shows `command not found` → go to [brew.sh](https://brew.sh), copy the command at the top, paste it in Terminal, press enter and follow along. **at the end it shows "Next steps" with 2–3 commands, run those too.** then close Terminal and open it again.

### b. Download this folder

green **Code** button on this page → **Download ZIP**. open it from Downloads, you'll get a folder `VLSI_Magic_MacOS-main`.

### c. Run the installer

type `bash` and a space in Terminal, drag `install.sh` from that folder into the Terminal window, press enter.
```
bash /Users/yourname/Downloads/VLSI_Magic_MacOS-main/install.sh
```
- if a pop-up asks about **Downloads** or **Desktop** access → **Allow**
- it takes 10–15 min, lots of text scrolls, that's fine
- done when it says **`Done! Magic 8.3.709 is installed.`**

### d. Log out and back in

Apple menu → **Log Out**, log back in. only needed the first time.

---

## 2. Open Magic

double-click **Magic** on your Desktop.

- a **Terminal window** opens first. **leave it open** (minimise it), closing it closes Magic.
- the **layout window** (black) is where you draw.
- the **console window** (text) is where you type commands. it's often hiding behind the layout window.
- the column of coloured squares on the right of the layout window is the **layer toolbar**.

your files are saved in the **magic-work** folder (Finder → Go → Home → magic-work).

---

## 3. Drawing with the mouse

everything in Magic happens inside **the box**, a white rectangle you draw first.

| To do this | Do this |
|---|---|
| draw the box | **click** for the bottom-left corner, **right-click** (two-finger click) for the top-right corner |
| paint a layer into the box | move the mouse onto that layer in the toolbar and press **p** |
| erase a layer from the box | mouse on that layer in the toolbar, press **e** |
| see the grid | **g** (1 square = 1 λ = 0.09 µm) |
| see the box size | **b** (prints its size in λ in the console) |
| zoom in / out | **Z** (shift+z) / **z** |
| fit everything on screen | **v** |
| move around | arrow keys, or scroll |
| select what's under the mouse | **s** (press again to grab more of what's connected) |
| move / copy / delete the selection | **m** / **c** / **d** (move and copy go to where the mouse is) |
| undo / redo | **u** / **U** |
| show design rule errors | white dots appear by themselves. box around them, press **?** to see why |

keys only work when the mouse pointer is over the layout window. the full key list is in [`CHEATSHEET.txt`](CHEATSHEET.txt), or press **h** in Magic.

**layers you'll use:**

| Layer | What it is |
|---|---|
| `nwell` | the area where PMOS transistors go |
| `pdif` / `ndif` | p / n diffusion: source and drain of PMOS / NMOS |
| `poly` | the gate. where poly crosses diffusion, you get a transistor |
| `pdc` / `ndc` | contact from metal 1 down to p / n diffusion |
| `pc` | contact from metal 1 down to poly |
| `nsc` | n-well contact: connects the n-well to Vdd (every n-well needs one) |
| `m1`, `m2` | metal 1, metal 2 (wires). `m2c` connects them |

---

## 4. Your first layout: an inverter

turn the grid on (**g**) and count squares as you draw. sizes are width × height in λ.

```
   ┌──────── m1 (Vdd) ────────┐
   │ nsc         nwell        │
   │   pdc │poly│ pdc         │   ← PMOS: pdif 12×8, poly 2 wide crossing it
   │       │    │             │
 A─m1─pc───┤    ├── m1 ──── Y │   ← input on poly, output joins both drains
   │       │    │             │
   │   ndc │poly│ ndc         │   ← NMOS: ndif 12×4
   └──────── m1 (GND) ────────┘
```

1. **n-well:** box 25 × 29 at the top, paint `nwell`.
2. **PMOS:** inside the n-well, box 12 × 8, paint `pdif`.
3. **NMOS:** below the n-well (leave a gap), box 12 × 4, paint `ndif`.
4. **gate:** a tall box 2 wide, running down through the middle of both pdif and ndif, paint `poly`. the two transistors appear where it crosses.
5. **contacts:** on the left and right ends of the pdif, boxes 4 wide covering its full height (4 × 8) → paint `pdc`. same on the ndif (4 × 4) → `ndc`.
6. **input contact:** a 4 × 4 box touching the left side of the poly, between the two transistors → paint `pc`.
7. **n-well contact:** a 4 × 4 box inside the top of the n-well → paint `nsc`.
8. **metal:** paint `m1`, 4 wide:
   - a strip along the top over the `nsc` (Vdd), and down to the left `pdc`
   - a strip along the bottom (GND), and up to the left `ndc`
   - a strip joining the right `pdc` and right `ndc`, then out to the right (output)
   - a strip from the `pc` out to the left (input)
9. **labels:** make a tiny box (click and right-click on the same spot) on each metal and type in the console:
   `label Vdd` on the top strip, `label GND` on the bottom, `label A` on the input, `label Y` on the output.

no white dots? **save:** type `save inverter` in the console. white dots? box around them, press **?**, it tells you what's too small or too close.

> **want to see a correct one first?** copy this whole block (copy button at its top right), click in the console, paste with **ctrl + V** (or cmd + V), press enter, then press **v** over the layout window. it draws a finished inverter you can copy from.
> ```
> load inverter_example
> box -8 -5 17 24; paint nwell
> box -1 2 11 10; paint pdif
> box -1 -17 11 -13; paint ndif
> box 4 -20 6 13; paint poly
> box -1 2 3 10; paint pdc
> box 7 2 11 10; paint pdc
> box -1 -17 3 -13; paint ndc
> box 7 -17 11 -13; paint ndc
> box 0 -10 4 -6; paint pc
> box 6 16 10 20; paint nsc
> box -8 16 17 20; paint m1
> box -1 10 3 16; paint m1
> box 7 -13 11 2; paint m1
> box 7 -10 20 -6; paint m1
> box -10 -10 0 -6; paint m1
> box -1 -21 3 -17; paint m1
> box -8 -25 17 -21; paint m1
> box -9 -8 -9 -8; label A
> box 19 -8 19 -8; label Y
> box 0 18 0 18; label Vdd
> box 0 -23 0 -23; label GND
> ```
> type `load inverter` to go back to yours.

---

## 5. Simulate it in ngspice

1. **get the netlist:** with your inverter open, type `spiceout` in the console. it makes `inverter.spice` in magic-work, with all the parasitic capacitances, ready for ngspice.
   use `spiceout` instead of `extract all` + `ext2spice`: with this Magic version those give a file ngspice rejects, or worse, one that runs but gives delays ~15% too fast.
2. **get `TSMC_180nm.txt`** (the transistor models) from Moodle and put it in magic-work. (`SCN6M_DEEP.09.tech27`, Magic's layer rules, is already built in, you don't need to do anything with it.)
3. **run the test** the installer left in magic-work. in a new Terminal window:
   ```
   cd ~/magic-work
   ngspice inverter_test.cir
   ```
4. a plot of A and Y opens, and Terminal shows the delays and power, roughly:
   ```
   tphl  =  6.1e-11     (~61 ps)
   tplh  =  7.6e-11     (~76 ps)
   pavg  =  2.1e-06     (~2.1 µW)
   ```
   type `quit` to close ngspice.

`inverter_test.cir` is commented, copy it for your own circuits. change `A`/`Y` to your pin names and set your name/roll in `curplottitle`. edit it in VS Code, or in TextEdit with Edit → Substitutions → **Smart Quotes off** (curly quotes break ngspice).

---

## 6. Bigger circuits

- make each block its own layout: `load dff` to start one, `save dff` to save, then `spiceout` and test it alone.
- to place a block inside another, type `getcell inverter`, then wire it up with metal. press **x** over a placed block to see inside it.
- **label the pins again in the top layout** (Vdd, GND, inputs, outputs). labels inside a placed block become names like `inverter_0/Vdd` in the netlist, so if the top layout has no `Vdd` label, your test file isn't powering anything, and nothing warns you.
- in the .spice file, a transistor line looks like `M1001 Y A Vdd Vdd CMOSP ...`. the 4th name is the body: for PMOS it must be `Vdd`. if it's something like `w_n6_n6#`, that n-well is missing its `nsc`.

---

## 7. If something goes wrong

| Problem | Fix |
|---|---|
| `brew: command not found` | Homebrew isn't installed, or you skipped its "Next steps". redo 1a, then open a new Terminal. |
| installer stops with a red ERROR | copy the last ~30 lines and send them to whoever sent you this. |
| "Operation not permitted" running the installer | you clicked "Don't Allow". System Settings → Privacy & Security → Files and Folders → Terminal → turn on Downloads, run it again. |
| no Magic icon on the Desktop | it's in your home folder instead (Finder → Go → Home → `Magic.command`). |
| no layout window / "couldn't connect to display" | log out and back in (1d). still stuck? open XQuartz (Applications → Utilities) and try again. |
| Magic suddenly closed | you closed the Terminal window that opened with it. leave that one open. |
| keys do nothing | the mouse pointer has to be over the layout window. |
| typing `:` in front of a command gives "invalid command name" | in the console, type commands without `:` (the `:` is only for typing commands in the layout window). |
| `ngspice: command not found` | open a new Terminal. still there? paste `eval "$(/opt/homebrew/bin/brew shellenv)"` and try again. |
| ngspice: "unknown model pfet" / "unknown parameter (\*)" | make the netlist with `spiceout`, not `ext2spice`. |
| ngspice: can't find `TSMC_180nm.txt` | put it in magic-work, next to the .cir file. |
| cmd + Q closed everything | cmd + Q quits Magic too. save often. to quit Magic, type `quit` in the console. |

---

## Uninstall

```
bash ~/.local/magic/share/magic-easy/uninstall.sh
```
your layouts in magic-work are kept.

the installer builds Magic and the Tcl/Tk it runs on into a hidden folder `~/.local/magic`, installs ngspice, gnu-sed and XQuartz with Homebrew, turns on XQuartz's three-button mouse, writes `~/.magicrc` (backing up any old one), creates magic-work with a test file, puts a Magic icon on the Desktop, and adds a PATH line to `~/.zshrc` (and Homebrew's to `~/.zprofile` if missing).
