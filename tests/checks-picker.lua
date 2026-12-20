
  local team = game.forces.player
  local chest = game.surfaces[1].create_entity{name="requester-chest",position={-5,0},force=team}
  local sec = chest.get_logistic_point(member.logistic_container).add_section()
  sec.set_slot(1,{value={name="solid-fuel",quality="normal"},min=10})
  local slot = sec.get_slot(1)
  local choices = picker.choices(team,slot,true)
  local target
  for _, choice in ipairs(choices) do
    log(choice.entry.recipe.name .. " => " .. choice.parts[1].value.name)
    if choice.entry.recipe.name=="solid-fuel-from-light-oil" then target=choice.entry.recipe.name end
  end
  assert(#choices>=3 and target)
  local data={enabled=true}
  local player={force=team,gui={screen={}},print=function(msg) log(msg[1]) end}
  local function choose(button)
    data.pending={section=sec,index=1,group=sec.group,slot=slot,barrels=true,buttons={[5]=target}}
    picker.select(player,data,{index=button},replace)
    assert(not data.pending)
  end
  choose(6)
  assert(sec.get_slot(1).value.name=="solid-fuel")
  sec.set_slot(1,{value=slot.value,min=15})
  choose(5)
  assert(sec.get_slot(1).min==15)
  sec.set_slot(1,slot)
  choose(5)
  assert(sec.get_slot(1).value.name=="light-oil-barrel" and sec.get_slot(1).min==2)
  log("Picker PASS")
  local function uranium(item,n)
    local request={value={type="item",name=item,quality="normal"},min=n}
    local found={}
    for _,c in ipairs(picker.choices(team,request,false)) do
      found[c.entry.recipe.name]=c
      log(item.." "..c.entry.recipe.name.." "..c.parts[1].min)
    end
    return found
  end
  local u=uranium("uranium-238",6)
  assert(u["uranium-processing"].parts[1].min==61)
  assert(u["nuclear-fuel-reprocessing"].parts[1].min==10)
  local k=u["kovarex-enrichment-process"]
  assert(k.entry.loss and k.parts[1].min==40 and k.parts[2].min==11)
  local v=uranium("uranium-235",10)
  local enriched=v["kovarex-enrichment-process"]
  assert(not enriched.entry.loss and enriched.parts[1].min==40 and enriched.parts[2].min==32)
  sec.set_slot(2,{value={name="uranium-235",quality="normal"},min=10})
  assert(replace(sec,2,team,false,enriched.entry))
  assert(sec.get_slot(2).min==40 and sec.get_slot(3).min==32)
  log("Uranium PASS")
  local test = chest.get_logistic_point(member.logistic_container).add_section("duplicate test")
  test.set_slot(1,slot)
  local function pending()
    data.pending={section=test,index=1,group=test.group,slot=slot,barrels=true,buttons={[5]=target},empty=true}
  end
  test.clear_slot(1)
  pending()
  picker.select(player,data,{index=7,tags={cancel=true}},replace)
  assert(not test.get_slot(1).value)
  pending()
  picker.select(player,data,{index=8,tags={keep=true}},replace)
  assert(test.get_slot(1).min==10)
  test.clear_slot(1)
  pending()
  picker.select(player,data,{index=5},replace)
  assert(test.get_slot(1).value.name=="light-oil-barrel")
  log('Deferred request PASS')
  local group=chest.get_logistic_point(member.logistic_container).add_section("slot order")
  local function put(i,name,n)
    group.set_slot(i,{value={name=name,quality="normal"},min=n})
  end
  put(2,"electronic-circuit",11)
  put(6,"iron-plate",70)
  put(5,"processing-unit",10)
  assert(replace(group,5,team,true))
  assert(group.get_slot(2).min==211 and group.get_slot(6).min==70)
  assert(group.get_slot(5).value.name=="advanced-circuit")
  assert(group.get_slot(7).value.name=="sulfuric-acid-barrel")
  assert(not group.get_slot(1).value and not group.get_slot(4).value)
  put(12,"processing-unit",10)
  local saved=group.get_slot(12)
  group.clear_slot(12)
  assert(replace(group,12,team,true,nil,{slot=saved,empty=true}))
  assert(group.get_slot(2).min==411 and group.get_slot(5).min==40 and group.get_slot(7).min==2)
  assert(not group.get_slot(12).value)
  put(12,"copper-cable",10)
  saved=group.get_slot(12)
  group.clear_slot(12)
  assert(replace(group,12,team,false,nil,{slot=saved,empty=true}))
  assert(group.get_slot(12).value.name=="copper-plate" and not group.get_slot(8).value)
  log("Slot order PASS")
  assert(not settings.player_default["ia-from-start"].value)
  assert(not settings.player_default["ia-barrels"].value)
  group=chest.get_logistic_point(member.logistic_container).add_section("first free")
  put(2,"iron-plate",70)
  put(7,"electronic-circuit",11)
  put(5,"processing-unit",10)
  assert(replace(group,5,team,true,nil,nil,true))
  assert(group.get_slot(7).min==211 and group.get_slot(2).min==70)
  assert(group.get_slot(1).value.name=="advanced-circuit")
  assert(group.get_slot(3).value.name=="sulfuric-acid-barrel")
  assert(not group.get_slot(5).value)
  data.pending={section=group,index=12,group=group.group,slot=slot,barrels=true,
                buttons={[5]=target},empty=true,from_start=true}
  picker.select(player,data,{index=5},replace)
  assert(group.get_slot(4).value.name=="light-oil-barrel" and not group.get_slot(12).value)
  log("First free and defaults PASS")
end)
