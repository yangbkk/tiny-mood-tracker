#!/usr/bin/env lua

-- tiny-mood-tracker: A minimalist, zero-dependency CLI mood tracker in pure Lua

local DATA_FILE = os.getenv("HOME") and (os.getenv("HOME") .. "/.tiny_mood_history.csv") or "tiny_mood_history.csv"

local MOODS = {
    ["1"] = { label = "Awful",   icon = "[1/5] :(" },
    ["2"] = { label = "Bad",     icon = "[2/5] :/" },
    ["3"] = { label = "Okay",    icon = "[3/5] :|" },
    ["4"] = { label = "Good",    icon = "[4/5] :)" },
    ["5"] = { label = "Great",   icon = "[5/5] :D" },
}

local function print_help()
    print([[
tiny-mood-tracker - Minimalist CLI mood logger

Usage:
  lua mood.lua log <1-5> [note]   Log your current mood (1=Awful to 5=Great)
  lua mood.lua history [limit]    Show recent mood entries (default: 10)
  lua mood.lua stats              Show mood summary statistics
  lua mood.lua help               Show this help message

Examples:
  lua mood.lua log 5 "Shipped my first Lua open-source script!"
  lua mood.lua log 3
  lua mood.lua history 5
]])
end

local function sanitize(str)
    if not str then return "" end
    return str:gsub("[\r\n,]", " ")
end

local function log_mood(score, note)
    local mood = MOODS[tostring(score)]
    if not mood then
        io.stderr:write("Error: Mood score must be a number between 1 and 5.\n")
        os.exit(1)
    end

    local file, err = io.open(DATA_FILE, "a")
    if not file then
        io.stderr:write("Error opening data file: " .. tostring(err) .. "\n")
        os.exit(1)
    end

    local timestamp = os.date("%Y-%m-%d %H:%M:%S")
    local clean_note = sanitize(note)
    file:write(string.format("%s,%s,%s,%s\n", timestamp, score, mood.label, clean_note))
    file:close()

    print(string.format("Logged: %s %s (%s)", mood.icon, mood.label, timestamp))
    if clean_note ~= "" then
        print("Note:   " .. clean_note)
    end
end

local function read_entries()
    local file = io.open(DATA_FILE, "r")
    if not file then return {} end

    local entries = {}
    for line in file:lines() do
        local ts, score, label, note = line:match("^([^,]+),([^,]+),([^,]+),(.*)$")
        if ts and score then
            table.insert(entries, {
                timestamp = ts,
                score = tonumber(score),
                label = label,
                note = note or ""
            })
        end
    end
    file:close()
    return entries
end

local function show_history(limit)
    local entries = read_entries()
    if #entries == 0 then
        print("No mood entries found yet. Try: lua mood.lua log 4 \"Feeling productive\"")
        return
    end

    local count = tonumber(limit) or 10
    local start_idx = math.max(1, #entries - count + 1)

    print(string.format("\n--- Recent Mood History (Last %d) ---", math.min(count, #entries)))
    for i = #entries, start_idx, -1 do
        local e = entries[i]
        local mood = MOODS[tostring(e.score)] or { icon = "[?/5]" }
        local note_str = (e.note ~= "") and (" - " .. e.note) or ""
        print(string.format("%s | %s %-6s%s", e.timestamp, mood.icon, e.label, note_str))
    end
    print("")
end

local function show_stats()
    local entries = read_entries()
    if #entries == 0 then
        print("No data available for statistics yet.")
        return
    end

    local counts = { [1]=0, [2]=0, [3]=0, [4]=0, [5]=0 }
    local total_score = 0

    for _, e in ipairs(entries) do
        if counts[e.score] then
            counts[e.score] = counts[e.score] + 1
            total_score = total_score + e.score
        end
    end

    local avg = total_score / #entries
    print("\n--- Mood Statistics ---")
    print(string.format("Total Logs:   %d", #entries))
    print(string.format("Average Mood: %.2f / 5.00\n", avg))

    for i = 5, 1, -1 do
        local m = MOODS[tostring(i)]
        local c = counts[i]
        local pct = (c / #entries) * 100
        local bar = string.rep("#", math.floor(pct / 5))
        print(string.format("%-6s (%d): %-20s %3d (%.1f%%)", m.label, i, bar, c, pct))
    end
    print("")
end

-- Main CLI Router
local cmd = arg[1]

if not cmd or cmd == "help" or cmd == "--help" or cmd == "-h" then
    print_help()
elseif cmd == "log" then
    log_mood(arg[2], arg[3])
elseif cmd == "history" then
    show_history(arg[2])
elseif cmd == "stats" then
    show_stats()
else
    io.stderr:write("Unknown command: " .. tostring(cmd) .. "\n\n")
    print_help()
    os.exit(1)
end
