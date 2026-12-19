# Normal snap-fit case

Choose Normal for a thick rubber or plastic USB plug housing or stiff strain relief. It adds 5 mm of depth over Slim. Route the cable with slack. If the cover bows or loads the USB socket, change the cable or case before closing it.

For Waveshare Pico-ePaper-2.9 (19408) with a Raspberry Pi Pico 2 WH. All dimensions are in millimetres. The design uses the published 82 x 38 board outline. The depth, cable boot and header clearances are estimates. Only the Slim snap-fit build has been confirmed in a physical test.

## Print

1. Print Fit-check.stl first. This short section duplicates the front lip and board pocket. With the USB unplugged, check that the board seats without pressure and all four edges of the active image are visible. Remove the test piece before assembly.
2. Print 01-Bezel.stl and 02-Back.stl. Both outer faces sit on the build plate. For a smooth face use a smooth plate.
3. Print ONE 03-Stand file. Start with 25 degrees back from vertical. Use 15 degrees for a more upright screen or 35 degrees if you look down at the display. The same enclosure drops into any of the three. Print the stand on its side as exported.
4. Use a 0.4 mm nozzle, 0.20 mm layers, 3 walls, 4 top and bottom layers and 15-20% infill in PLA or PETG. Use 100% scale and start without supports. Remove any first-layer flare before fitting. A small brim on the stand is optional.

## Testing and releasing the clips

Print Snap-test.stl first. It contains two separate pieces and works for either size. Use PETG, a 0.4 mm nozzle, 0.2 mm layers and three walls. Keep supports out of the slots. Use the same settings for both halves. The vertical tabs can split along layer lines, especially in brittle PLA.

Hold the test wall with its slot near the bottom. Point the hook toward the wall and slide the tab down the inside until its base seats on the rim. Check that the hook catches and releases several times. If it binds, check for sag inside the slot and remove any burrs. If the tab cracks or stays bent, stop before printing the case.

Print the new bezel and back as a pair. Try them empty first. Align the locating lips and press evenly around the rear perimeter until all four hooks engage. Check the two slots above and two below. Never press the screen. If the empty case closes but the loaded case resists, check the electronics clearance.

To open, unplug and lift the case out of the stand. Press each hook inward through its slot with a blunt plastic tool just until it clears the edge. Ease that seam apart with a plastic pick to keep it from relatching. Release one long edge, then the other. Keep tools away from the board and glass.

## Assemble

- Lay the bezel face down on a soft clean surface. Fit the display face down from the back. The front lip should touch only the outer margin. Do not flex the glass or pinch its ribbon.
- Plug the cable into the Pico and lay the cable through the open channel on the appropriate side before fitting the back. Both channels are 19 mm wide. Leave slack in the cable.
- Lower the vented back with its rails facing inward. The four inner rails leave 6 mm for the display and its driver PCB near the long edges. Check for components, solder pins and ribbon under each rail. Stop if there is resistance or the seams do not close freely.
- If the board rattles, use thin pieces of soft nonconductive foam on the rail ends only where they face bare PCB. Avoid pressing on the screen or components. There is 23 mm from the screen seating plane to the inside of the back in the centre.

## Files and dimensions

Case 90 x 46 x 27.2. Board pocket 83.2 x 39.2. Viewing opening 79.8 x 34.4. Stand footprint 66 x 54. The two side cutouts accommodate either board orientation.

Desk-display.step contains the three assembled solids at 25 degrees. It excludes electronics. build.py regenerates the STEP and STLs with CadQuery 2.8 and trimesh. render.py uses VTK and Display-sample.png to regenerate the illustrative preview. Run scripts in this folder.

Board reference https://www.waveshare.com/wiki/Pico-ePaper-2.9
