# Parts list

| Quantity | Part | Notes |
| --- | --- | --- |
| 1 | [Raspberry Pi Pico 2 WH](https://piaustralia.com.au/products/raspberry-pi-pico-2wh) | RP2350, Wi-Fi and presoldered headers |
| 1 | [Waveshare Pico-ePaper-2.9](https://www.waveshare.com/Pico-ePaper-2.9.htm) | SKU 19408, monochrome, 296 x 128. The B V4 tri-colour version uses a different driver. [Australian supplier](https://piaustralia.com.au/products/pico-epaper-2-9-ic-test-board) |
| 1 | Micro-USB data cable | Used for firmware installation and power |
| 1 | 5 V USB power supply | For independent desk operation |
| Optional | PLA or PETG | Print one bezel, one back and one stand. Allow about 100 g of filament. |
| Optional | Thin insulating foam, removable tape and rubber feet | Adjust for printer tolerances and desk grip |

## Assembly

With power disconnected, align the Pico USB connector with the USB outline on the display board. Seat both header rows evenly. Check the [Waveshare mounting diagram](https://www.waveshare.com/wiki/Pico-ePaper-2.9) before applying power.

| Signal | Pico pin |
| --- | --- |
| DIN | GP11 |
| CLK | GP10 |
| CS | GP9 |
| DC | GP8 |
| RST | GP12 |
| BUSY | GP13 |
| Power and return | VSYS and GND |

Choose a [case and closure](README.md#enclosure) to suit your USB plug. PETG is recommended for snap-fit tabs. See the [normal print guide](Case/Print-guide.md) or [slim print guide](Case-Slim/Print-guide.md) for assembly tolerances and cable routing.
