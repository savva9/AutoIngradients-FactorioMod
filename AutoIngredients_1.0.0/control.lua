local recipes = require("ingredients")
local calculate = recipes.calculate
local picker = require("picker")
local events = defines.events
local panel_name = "ia-requests-panel"
local shortcut = "ia-ingredients"
local member = defines.logistic_member_index
local requesters = {
  character = member.character_requester,
  ["logistic-container"] = member.logistic_container,
  ["space-platform-hub"] = member.space_platform_hub_requester,
  ["cargo-landing-pad"] = member.cargo_landing_pad_requester,
  ["spider-vehicle"] = member.spidertron_requester,
  car = member.car_requester,
  ["rocket-silo"] = member.rocket_silo_requester,
  roboport = member.roboport_requester
}

local function state(player)
  storage.players = storage.players or {}
  local data = storage.players[player.index] or {enabled=player.is_shortcut_toggled(shortcut)}
  storage.players[player.index] = data
  return data
end

local function snapshot(data, entity)
  data.before = {}
  local id = requesters[entity.type]
  local point = id and entity.get_logistic_point(id)
  if not point then return end
  for _, section in pairs(point.sections) do
    if section.is_manual then
      data.before[section.index] = {group=section.group, filters=section.filters}
    end
  end
end

local function open(player, entity)
  local data = state(player)
  data.entity = entity
  snapshot(data, entity)
end

local function close(player)
  picker.dismiss(player, state(player))
  local data = state(player)
  data.entity, data.before = nil, nil
end

local function sync(player)
  player.set_shortcut_toggled(shortcut, state(player).enabled)
end

script.on_event({events.on_player_created, events.on_player_joined_game}, function(e)
  sync(game.get_player(e.player_index))
end)

script.on_configuration_changed(function()
  for _, player in pairs(game.players) do
    -- Remove the floating and anchored controls from earlier releases.
    for _, root in ipairs({player.gui.screen, player.gui.relative}) do
      if root[panel_name] then root[panel_name].destroy() end
    end
    picker.dismiss(player, state(player))
    local plus = player.gui.relative["ia-existing-plus"]
    if plus then plus.destroy() end
    state(player).existing = nil
    state(player).pos = nil
    sync(player)
  end
end)
script.on_event(events.on_gui_opened, function(e)
  local player = game.get_player(e.player_index)
  local entity = e.entity
  if e.gui_type == defines.gui_type.controller or player.opened_self then entity = player.character end
  if entity and entity.valid and requesters[entity.type] then
    open(player, entity)
  else
    close(player)
  end
end)

script.on_event({events.on_gui_closed, events.on_player_left_game}, function(e)
  close(game.get_player(e.player_index))
end)
script.on_event(events.on_player_removed, function(e)
  if storage.players then storage.players[e.player_index] = nil end
end)
local function toggle(e)
  local player = game.get_player(e.player_index)
  local data = state(player)
  picker.dismiss(player, data)
  data.enabled = not data.enabled
  sync(player)
end
script.on_event(events.on_lua_shortcut, function(e)
  if e.prototype_name == shortcut then toggle(e) end
end)
-- Prepare all changes on a copy before assigning the manual section once.
local function replace(section, index, force, barrels, entry, pending, from_start)
  local slots = section.filters
  local source = pending and pending.slot or slots[index]
  local parts = calculate(force, source, barrels, entry)
  if not parts or #parts == 0 then return false end
  if not pending or not pending.empty then slots[index] = {} end
  local next_slot = from_start and 1 or index
  -- Clearing a pending request can trim trailing slots. Keep the array dense.
  for i = #slots + 1, next_slot - 1 do slots[i] = {} end
  for _, part in ipairs(parts) do
    local match
    for _, other in ipairs(slots) do
      local value = other.value
      if value and value.name == part.value.name and value.quality == part.value.quality
        and value.type == "item" and value.comparator == "=" then
        match = other
        break
      end
    end
    if match then
      match.min = (match.min or 0) + part.min
      if match.max then match.max = math.max(match.max, match.min) end
      part = match
    else
      while slots[next_slot] and slots[next_slot].value do next_slot = next_slot + 1 end
      slots[next_slot] = part
      next_slot = next_slot + 1
    end
    if part.min > 2147483647 or (part.max and part.max > 2147483647) then
      error("Logistic count out of range")
    end
  end
  section.filters = slots
  return true
end

local function process(player, data, section, index, slot)
  local prefs = settings.get_player_settings(player)
  local barrels = prefs["ia-barrels"].value
  local from_start = prefs["ia-from-start"].value
  local choices = picker.choices(player.force, slot, barrels)
  if #choices == 0 then return false end
  if #choices == 1 and not choices[1].entry.loss then
    return replace(section, index, player.force, barrels, choices[1].entry, nil, from_start)
  end
  picker.show(player, data, section, index, slot, choices, barrels)
  section.clear_slot(index)
  data.pending.empty = true
  data.pending.from_start = from_start
  return true
end

script.on_event(events.on_gui_click, function(e)
  if not e.element.valid or not e.element.tags.ia_recipe_picker then return end
  local player = game.get_player(e.player_index)
  local data = state(player)
  local ok, err = pcall(picker.select, player, data, e.element, replace)
  if not ok then
    picker.dismiss(player, data)
    log("Auto Ingredients: " .. tostring(err))
    player.print({"ia.failed"})
  end
end)

local function changed(e)
  if not e.player_index or not e.entity.valid or not requesters[e.entity.type] then return end
  local section = e.section
  if not section.valid or not section.is_manual then return end
  local player = game.get_player(e.player_index)
  local data = state(player)
  local index = e.slot_index
  local prev = data.entity == e.entity and data.before and data.before[section.index]
  local old = prev and prev.group == section.group and prev.filters[index]
  local slot = section.get_slot(index)
  local value = slot.value
  local edited = old and old.value and value and old.value.name == value.name
  if data.enabled and not edited and value and value.type == "item" and (slot.min or 0) > 0 then
    picker.dismiss(player, data)
    local ok, result = pcall(process, player, data, section, index, slot)
    if not ok then
      picker.dismiss(player, data)
      log("Auto Ingredients: " .. tostring(result))
      player.print({"ia.failed"})
    elseif not result then
      player.print({"ia.none", prototypes.item[value.name].localised_name})
    end
  end
  if data.entity == e.entity and section.valid then
    data.before[section.index] = {group=section.group, filters=section.filters}
  end
end
script.on_event(events.on_entity_logistic_slot_changed, changed)
