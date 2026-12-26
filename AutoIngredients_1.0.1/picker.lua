local recipes = require("ingredients")
local picker = {}
local window = "ia-recipe-picker"

function picker.choices(force, slot, barrels)
  local choices = {}
  for _, entry in ipairs(recipes.options(force, slot.value.name)) do
    local parts = recipes.calculate(force, slot, barrels, entry)
    if #parts > 0 then
      choices[#choices+1] = {entry=entry, parts=parts}
    end
  end
  return choices
end

function picker.dismiss(player, data)
  local frame = player.gui.screen[window]
  if frame then frame.destroy() end
  data.pending = nil

end

local function cancel(frame)
  frame.add{type="button", caption={"ia.cancel"}, tags={ia_recipe_picker=true, cancel=true}}
end

function picker.show(player, data, section, index, slot, choices, barrels)
  local frame = player.gui.screen.add{type="frame", name=window, direction="vertical",
    caption={"ia.choose", prototypes.item[slot.value.name].localised_name, slot.min}}
  local list = frame.add{type="scroll-pane", direction="vertical",
    horizontal_scroll_policy="never", vertical_scroll_policy="auto"}
  list.style.maximal_height = math.floor(player.display_resolution.height / player.display_scale * 0.55)
  local pending = {section=section, group=section.group, index=index, slot=slot,
    barrels=barrels, buttons={}}
  data.pending = pending
  for _, choice in ipairs(choices) do
    local recipe = choice.entry.recipe
    local button = list.add{type="button", tags={ia_recipe_picker=true},
      caption={"", "[recipe=" .. recipe.name .. "]  ", recipe.localised_name},
      tooltip=recipe.name}
    button.style.width = 390
    button.style.horizontal_align = "left"
    pending.buttons[button.index] = recipe.name
    if choice.entry.loss then
      local note = list.add{type="label",
        caption={"ia.loss", choice.entry.used, choice.entry.outputs[slot.value.name]}}
      note.style.font_color = {r=1, g=0.72, b=0.3}
      note.style.single_line = false
      note.style.maximal_width = 385
    end
    local grid = list.add{type="table", column_count=4}
    for _, part in ipairs(choice.parts) do
      local item = part.value
      local quality = item.quality ~= "normal" and ",quality=" .. item.quality or ""
      local label = grid.add{type="label",
        caption="[item=" .. item.name .. quality .. "] × " .. part.min,
        tooltip=prototypes.item[item.name].localised_name}
      label.style.minimal_width = 88
    end
    grid.style.bottom_margin = 8
  end
  local actions = frame.add{type="flow", direction="horizontal"}
  actions.add{type="button", caption={"ia.keep"}, tags={ia_recipe_picker=true,keep=true}}
  cancel(actions)
  frame.force_auto_center()
  frame.bring_to_front()
end

local function unchanged(p)
  local section = p.section
  if not section.valid or not section.is_manual or section.group ~= p.group then return false end
  local slot, old = section.get_slot(p.index), p.slot
  if p.empty then return not slot.value end
  return slot.value and slot.value.name == old.value.name and slot.value.type == old.value.type
    and slot.value.quality == old.value.quality and slot.value.comparator == old.value.comparator
    and slot.min == old.min and slot.max == old.max and slot.import_from == old.import_from
    and slot.request_from == old.request_from and slot.minimum_delivery_count == old.minimum_delivery_count
end

function picker.select(player, data, element, replace)
  local tags = element.tags or {}
  if tags.cancel then return picker.dismiss(player, data) end
  local p = data.pending
  if not p then return end
  local name = p.buttons[element.index]
  picker.dismiss(player, data)
  if not name and not tags.keep then return end
  if data.enabled and unchanged(p) then
    if tags.keep and p.empty then
      if not p.section.set_slot(p.index,p.slot) then
        if data.before then data.before[p.section.index] = {group=p.group,filters=p.section.filters} end
        return
      end
      return player.print({"ia.changed"})
    end
    for _, entry in ipairs(recipes.options(player.force, p.slot.value.name)) do
      if entry.recipe.name == name then
        if replace(p.section, p.index, player.force, p.barrels, entry, p, p.from_start) then
          if data.entity == p.section.owner and data.before then
            data.before[p.section.index] = {group=p.group, filters=p.section.filters}
          end
          return
        end
      end
    end
  end
  player.print({"ia.changed"})
end

return picker


