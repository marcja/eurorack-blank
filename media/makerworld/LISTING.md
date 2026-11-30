# MakerWorld listing

Everything for the listing of [`dist/makerworld/eurorack_blank.scad`](../../dist/makerworld/eurorack_blank.scad), in the order of the draft form.

## Raw model files

`eurorack_blank.scad` from `dist/makerworld/`, with **Open Source** ticked.

## Pictures & videos

Re-render after the model's look changes: `media/makerworld/render.sh`. Shots are defined in `scene.html`.

| Slot | File | Shows |
|---|---|---|
| Web/App cover 4:3 | `images/cover-4x3.png` | Six panels in six colours, headline and key features |
| App cover 3:4 | `images/cover-3x4.png` | The same, portrait |
| Model pictures, in this order | `images/styles.png` | The six back-support styles, labelled |
| | `images/sizes.png` | 1 to 46 HP, labelled |
| | `images/front-back.png` | The flush front next to the isogrid back |
| | `images/profile.png` | Arched vs flat support, side on |

MakerWorld asks for **real print photos** on covers. The renders are accurate, but once you have photos, consider a real photo for the 3:4 app cover.

**Real life photos (3 or more, covering 3 views).** These have to come from printed panels:
1. **In the case:** two or three blanks between real modules, face on, so the flush fit and the matching height show.
2. **Back:** a panel turned over, lit at a low angle so the isogrid and flanges cast shadows.
3. **On the plate:** a just-finished print on the build plate, face down, ideally a few widths at once.
4. (Optional) **Edge or fit close-up:** the side of a panel against a neighbouring module, showing there's no gap and no rubbing.
5. (Optional) **Colours:** a set in several filaments, matching the cover.

**Video (optional, 30 s or less, shown first on the page):** a phone clip of a panel being dropped into a gap and screwed in. It's a quick way to show the fit.

## Model information

**Model name** (50 characters max)
```
Eurorack Blank Panel, Customizable 1–46 HP
```

**Category:** type `music` or `electronics` and pick the closest match. Eurorack listings usually sit under Hobby & DIY → Electronics, or under a Music/Instruments category where one exists.

**Tags:** press Enter after each one.
```
eurorack, modular synth, blank panel, synthesizer, 3U, HP, doepfer, a-100, modular, synth DIY, panel, customizable, parametric, openscad, case
```

**License:** the repo is MIT, which allows adaptation, commercial use and redistribution. To match it, answer:
- Allow adaptations to be shared? **Yes**
- Allow commercial uses? **Yes**
- Allow sharing or redistributing? **Yes**
- Only for printing through Bambu Handy? **No**

The draft currently says No to the first three (Standard Digital File License). That's stricter than the code's own license, and since the source is public on GitHub anyway, it protects little.

**Description:** open `description.html` in a browser, select all, copy, and paste into the editor. Headings, lists and links carry over.

**Documentation:** optional. The description already covers print settings, so leave it empty unless you want to attach a PDF.

## After publishing

- On the live listing, click **Customize**, generate one panel, and check it lands centred on the plate.
- Add a **print profile** (Bambu Studio 3MF) with the settings from the description. Listings with a profile get the one-click Print button, and MakerWorld ranks them higher.
- Put the listing URL in the README's "On MakerWorld" paragraph.
