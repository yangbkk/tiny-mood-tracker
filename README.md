# tiny-mood-tracker

An ultra-lightweight, zero-dependency CLI mood tracker written in pure **Lua**.

## Features
- **Zero Dependencies:** Runs on standard Lua (5.1 - 5.4) or LuaJIT with no external libraries.
- **Local-First & Private:** Stores mood logs in a simple local CSV file (`~/.tiny_mood_history.csv`).
- **ASCII Statistics:** View mood averages and distribution bars directly in your terminal.

## Requirements
- [Lua](https://lua.org) 5.1+ or LuaJIT

## Usage

### Log a mood (1 = Awful, 5 = Great)
```bash
lua mood.lua log 5 "Finished my Lua CLI tool!"
lua mood.lua log 3
```

### View recent history
```bash
lua mood.lua history
lua mood.lua history 5
```

### View statistics
```bash
lua mood.lua stats
```

## Example Output
```text
--- Mood Statistics ---
Total Logs:   12
Average Mood: 3.92 / 5.00

Great  (5): ######               4 (33.3%)
Good   (4): ########             5 (41.7%)
Okay   (3): ###                  2 (16.7%)
Bad    (2): #                    1 (8.3%)
Awful  (1):                      0 (0.0%)
```

## License
MIT License - see the [LICENSE](LICENSE) file for details.
