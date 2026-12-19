# Slim snap-fit case

Slim works best with smaller USB plug housings. In our test, a medium-sized cable pushed the slip-fit back out, while the snap-fit back stayed flush. For thick rubber or plastic plug housings, Normal gives you 5 mm more depth. Route the cable with slack. If the cover bows or loads the USB socket, change the cable or case before closing it.

Print 01-Slim-Bezel and 02-Slim-Back as a pair. The original back would leave only 1 mm for the screen and driver board in this shell. Use the slim back to avoid loading the glass.

Choose one mounting option.

- With your original stand, print Original-stand-spacer. Drop it behind the closed case in the slot. Its 64 mm edge runs across the stand and its 16 mm edge runs up the back. A small piece of tape can hold it to the stand.
- For a new stand print one 03-Slim-Stand at your preferred angle from vertical. The 25 degree model matches the assembly preview. Use it without the spacer.

Print at 100% scale in PLA or PETG with 0.20 mm layers, 3 walls and 15-20% infill. The supplied orientations put both case exteriors on the bed and the stand on its side.

The case is 90 x 46 x 22.2 mm. The 2 mm front lip and window match the first design. There is 18 mm from the inner lip to the back cover. At the four edge rails the screen and driver board have 4 mm of clearance, reduced from 6 mm. These are estimated clearances.

## Testing and releasing the clips

Print Snap-test.stl first. It contains two separate pieces and works for either size. Use PETG, a 0.4 mm nozzle, 0.2 mm layers and three walls. Keep supports out of the slots. Use the same settings for both halves. The vertical tabs can split along layer lines, especially in brittle PLA.

Hold the test wall with its slot near the bottom. Point the hook toward the wall and slide the tab down the inside until its base seats on the rim. Check that the hook catches and releases several times. If it binds, check for sag inside the slot and remove any burrs. If the tab cracks or stays bent, stop before printing the case.

Print the new bezel and back as a pair. Try them empty first. Align the locating lips and press evenly around the rear perimeter until all four hooks engage. Check the two slots above and two below. Never press the screen. If the empty case closes but the loaded case resists, check the electronics clearance.

To open, unplug and lift the case out of the stand. Press each hook inward through its slot with a blunt plastic tool just until it clears the edge. Ease that seam apart with a plastic pick to keep it from relatching. Release one long edge, then the other. Keep tools away from the board and glass.

## Assembly

Lay the bezel face down on a clean soft surface. Lower the unplugged display into the pocket. Check that the edges sit evenly, then route the USB cable through the side cutout. Lower the rear cover gently. If there is resistance, check for interference at the PCB, header pins, ribbon and USB plug. Never force the lid closed. If needed, take up small amounts of play with soft insulating foam on the rail ends where they face bare PCB.

Slim-display.step contains the 25 degree assembly. Run build.py with CadQuery and trimesh to regenerate the models. Run render.py with VTK for the preview.
