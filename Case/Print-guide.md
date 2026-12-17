# Pico desk display

For Waveshare Pico-ePaper-2.9 (19408) with a Raspberry Pi Pico 2 WH. All dimensions are in millimetres. The design uses the published 82 x 38 board outline. The depth, cable boot and header clearances are estimates. No physical prototype has been tested.

## Print

1. Print Fit-check.stl first. This short section duplicates the front lip and board pocket. With the USB unplugged, check that the board seats without pressure and all four edges of the active image are visible. Remove the test piece before assembly.
2. Print 01-Bezel.stl and 02-Back.stl. Both outer faces sit on the build plate. For a smooth face use a smooth plate.
3. Print ONE 03-Stand file. Start with 25 degrees back from vertical. Use 15 degrees for a more upright screen or 35 degrees if you look down at the display. The same enclosure drops into any of the three. Print the stand on its side as exported.
4. Use a 0.4 mm nozzle, 0.20 mm layers, 3 walls, 4 top and bottom layers and 15-20% infill in PLA or PETG. Use 100% scale and start without supports. Remove any first-layer flare before fitting. A small brim on the stand is optional.

## Assemble

- Lay the bezel face down on a soft clean surface. Fit the display face down from the back. The front lip should touch only the outer margin. Do not flex the glass or pinch its ribbon.
- Plug the cable into the Pico and lay the cable through the open channel on the appropriate side before fitting the back. Both channels are 19 mm wide. Leave slack in the cable.
- Lower the vented back with its rails facing inward. The four inner rails leave 6 mm for the display and its driver PCB near the long edges. Check for components, solder pins and ribbon under each rail. Stop if there is resistance or the seams do not close freely.
- If the board rattles, use thin pieces of soft nonconductive foam on the rail ends only where they face bare PCB. Avoid pressing on the screen or components. There is 23 mm from the screen seating plane to the inside of the back in the centre.
- The lid is a slip fit. Hold both halves together when lifting. The stand captures the bottom seam. Use removable tape across the top seam if needed. No screws or glue are required. Add rubber feet under the stand if the cable slides it across the desk.

## Files and dimensions

Case 90 x 46 x 27.2. Board pocket 83.2 x 39.2. Viewing opening 79.8 x 34.4. Stand footprint 66 x 54. The two side cutouts accommodate either board orientation.

Desk-display.step contains the three assembled solids at 25 degrees. It excludes electronics. build.py regenerates the STEP and STLs with CadQuery 2.8 and trimesh. render.py uses VTK and Display-sample.png to regenerate the illustrative preview. Run scripts in this folder.

Board reference https://www.waveshare.com/wiki/Pico-ePaper-2.9
