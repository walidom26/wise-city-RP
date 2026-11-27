# V27.1 screenshots

All four captured from the integrated game scene (`scenes/main.tscn` loaded by
`gameshot.tscn`), 1280x720, Godot 4.7 under Xvfb.

| File | View | Brightness (mean/255) | Colours |
|---|---|---|---|
| 01_wide_day.png | Wide daytime city | 65.0 | 13,125 |
| 02_street_day.png | Street level, day | 59.4 | 36,516 |
| 03_building_day.png | Building close-up, day | 60.7 | 11,478 |
| 04_night_street.png | Street level, night (district_night=true) | 32.5 | 36,086 |

Reproduce with `./gameshot.tscn` in a non-headless run; see test-results/*.log.
