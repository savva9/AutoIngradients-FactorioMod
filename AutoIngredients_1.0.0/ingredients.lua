local candidates, barrels

-- Rebuild from prototypes after each load, without storing runtime objects in saves.
local function index_recipes()
  candidates, barrels = {}, {}
  for name, recipe in pairs(prototypes.recipe) do
    if not recipe.hidden and not recipe.parameter and not (prototypes.recipe_category.recycling and recipe.has_category("recycling"))
      and not name:find("recycling", 1, true) then
      local inputs, fluid, container = {}, nil, false
      for _, ing in ipairs(recipe.ingredients) do
        if ing.type == "item" then
          inputs[ing.name] = (inputs[ing.name] or 0) + ing.amount
          if ing.name == "barrel" or ing.name == "empty-barrel" then container = true end
        else
          fluid = ing
        end
      end
      local outputs, order = {}, {}
      for i, product in ipairs(recipe.products) do
        local item = product.name
        local count = recipe.get_product_amount(i)
        if product.type == "item" and count > 0 and #recipe.ingredients > 0 then
          if not outputs[item] then order[#order+1] = item end
          outputs[item] = (outputs[item] or 0) + count
          if fluid and container and (item == fluid.name .. "-barrel" or recipe.subgroup.name == "fill-barrel") then
            barrels[fluid.name] = {name=item, capacity=fluid.amount / count}
          end
        end
      end
      for _, item in ipairs(order) do
        local used = inputs[item] or 0
        local net = outputs[item] - used
        local list = candidates[item] or {}
        candidates[item] = list
        list[#list+1] = {recipe=recipe, count=net > 0 and net or outputs[item],
          loss=net <= 0, used=used, outputs=outputs}
      end
    end
  end
end

local function options(force, item)
  if not candidates then index_recipes() end
  local available, locked = {}, {}
  for _, entry in ipairs(candidates[item] or {}) do
    local name = entry.recipe.name
    local recipe = force.recipes[name]
    local list = recipe and recipe.enabled and available or locked
    if name == item then table.insert(list, 1, entry)
    else list[#list+1] = entry end
  end
  -- Retain the old fallback for items with no researched recipe.
  if #available == 0 and locked[1] then available[1] = locked[1] end
  return available
end

local function calculate(force, source, include_barrels, entry)
  entry = entry or options(force, source.value.name)[1]
  if not entry then return end
  local parts = {}
  for i, ing in ipairs(entry.recipe.ingredients) do
    local name, quality, amount = ing.name, "normal", ing.amount
    if ing.type == "fluid" then
      local barrel = include_barrels and barrels[name]
      if barrel then
        name, amount = barrel.name, amount / barrel.capacity
      else
        name = nil
      end
    else
      quality = entry.recipe.get_ingredient_quality(i, source.value.quality).name
    end
    local item = name and prototypes.item[name]
    if item and not item.hidden and not item.flags["only-in-cursor"] then
      local part
      for _, other in ipairs(parts) do
        if other.value.name == name and other.value.quality == quality then part = other end
      end
      if not part then
        part = {value={type="item",name=name,quality=quality,comparator="="}, min=0,
                import_from=source.import_from, request_from=source.request_from}
        parts[#parts+1] = part
      end
      part.min = part.min + amount
    end
  end
  for _, part in ipairs(parts) do
    local amount = part.min
    local function required(target)
      if entry.used == 0 then return math.ceil(amount * target / entry.count) end
      -- Charge a full first cycle, then reuse its returned inputs.
      local cycles = math.ceil(target / entry.count)
      local returned = entry.outputs[part.value.name] or 0
      return math.ceil(amount + (cycles - 1) * math.max(0, amount - returned))
    end
    part.min = required(source.min)
    if source.max then part.max = required(source.max) end
  end
  return parts
end

return {calculate=calculate, options=options}


