-- The AI on HappyScreen: what it thinks of the print, on a tile and on a page with the camera's picture.
-- ai-mips gets both from sep-ai; everything else is on its web page, port 7180.
local page = ui.page {title = "Creator 5 AI"}

local tile, verdict, detail, warping, check, switches, levels
local known = {}
local WARPING = {
  off = "Warping: no edge of this print can be watched",
  learning = "Warping: learning what it looks like",
  watching = "Warping: nothing has come up",
  no_view = "Warping: the camera sits differently. Line up the bed outline on the web page, port 7180",
}

local function show(text, colour)
  verdict:set {text = text, colour = colour}
  tile:set {value = text, colour = (colour == "danger" or colour == "warning") and colour or "accent"}
end

local function update(now)
  if now.down then
    show("Off", "dim")
    detail:set("text", "The AI isn't running. It may still be starting.")
    warping:hide()
    check:set("disabled", true)
    return
  end
  local score
  for _, label in ipairs(now.labels or {}) do
    if label.alert and type(label.score) == "number" then
      score = math.max(score or 0, label.score)
    end
  end
  local lifted = now.printing and now.warp and now.warp.state == "lifted"
  if now.error and now.error ~= "" then
    show("Problem", "warning")
  elseif now.raised then
    show("Looks wrong", "danger")
  elseif lifted then
    show("Warping?", "danger")
  elseif not now.printing then
    show("Ready", "text")
  elseif now.hits and now.hits > 0 then
    show("Unsure", "warning")
  else
    show(score and "Looks fine" or "Waiting", score and "success" or "text")
  end
  local about = now.status or ""
  if now.error and now.error ~= "" then
    about = now.error
  elseif score then
    about = ("%s. Last check: %d%% sure of a problem, warns at %d%%."):format(about, score * 100 + 0.5, now.warn_at * 100 + 0.5)
  end
  detail:set("text", about)
  if now.printing and now.warp_check and now.warp then
    warping:set {
      text = lifted and ("Warping: an edge is up about %.1f mm"):format(now.warp.mm) or WARPING[now.warp.state] or "",
      colour = lifted and "danger" or "dim",
    }
    warping:show()
  else
    warping:hide()
  end
  check:set {text = now.checking and "Checking..." or "Check now", disabled = now.checking and true or false}
  for name, switch in pairs(switches) do
    switch:set("value", now[name] and true or false)
  end
  -- only when it changed, or it would move under the finger
  for name, level in pairs(levels) do
    if now[name] and now[name] ~= known[name] then
      known[name] = now[name]
      level:set("value", math.floor(now[name] * 100 + 0.5))
    end
  end
end

local eye = page:app {
  run = "ai-" .. ui.arch, width = 480, height = 270, smooth = true, background = true, fps = 2, share = 0.6,
  on_message = function(_, now) update(now) end,
}
local below = page:row()
verdict = below:text {text = "Waiting", size = 24}
check = below:button {text = "Check now", colour = "accent", on_tap = function() eye:send {check = true} end}
detail = page:text {text = "", colour = "dim"}
warping = page:text {text = "", colour = "dim"}
warping:hide()

local function setting(name, text, about)
  return page:switch {
    text = text, detail = about,
    on_change = function(_, on) eye:send {settings = {[name] = on}} end,
  }
end
local function level(name, text, colour)
  return page:slider {
    text = text, min = 5, max = 99, value = 80, format = "%.0f%%", colour = colour,
    on_change = function(_, percent)
      known[name] = nil
      eye:send {settings = {[name] = math.floor(percent + 0.5) / 100}}
    end,
  }
end
levels = {
  warn_at = level("warn_at", "Warn when this sure", "warning"),
  pause_at = level("pause_at", "Pause when this sure", "danger"),
}
switches = {
  pause = setting("pause", "Pause the print", "Once per print, when it is as sure as set above"),
  warp_check = setting("warp_check", "Watch for warping", "Experimental. Warns when an edge comes up, never pauses"),
}
page:text {text = "More settings, photos and notifications are on its web page, port 7180 of this printer.", colour = "dim"}

tile = ui.tile {id = "ai", title = "AI", icon = "info", value = "Waiting", page = page}
