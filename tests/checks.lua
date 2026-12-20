script.on_init(function()
 local f=game.forces.player
 f.research_all_technologies()
 local c=game.surfaces[1].create_entity{name="requester-chest",position={0,0},force=f}
 local pt=c.get_logistic_point(defines.logistic_member_index.logistic_container)
 local s=pt.add_section("test")
 s.set_slot(4,{value={name="iron-plate",quality="normal"},min=12})
 local function put(i,name,n,q)
   s.set_slot(i,{value={name=name,quality=q or "normal"},min=n})
 end
 put(2,"iron-gear-wheel",5)
 assert(replace(s,2,f,false))
 assert(s.get_slot(4).min==22 and not s.get_slot(2).value)
 put(3,"copper-cable",5)
 assert(replace(s,3,f,false))
 assert(s.get_slot(3).min==3)
 put(5,"processing-unit",11,"rare")
 assert(replace(s,5,f,true))
 log(serpent.line(s.filters))
 assert(not s.get_slot(1).value and not s.get_slot(2).value)
 assert(s.get_slot(5).min==220)
 assert(s.get_slot(6).min==22)
 assert(s.get_slot(7).min==2)
 assert(s.get_slot(7).value.name=="sulfuric-acid-barrel")
 assert(s.get_slot(6).value.quality=="rare")
 assert(s.get_slot(7).value.quality=="normal")
 assert(#calculate(f,{min=11,value={name="processing-unit",quality="normal"}},false)==2)
 put(8,"iron-ore",10)
 local ore=picker.choices(f,s.get_slot(8),true)
 local crushing
 for _,choice in ipairs(ore) do
   log("Ore recipe: "..choice.entry.recipe.name)
   if choice.parts[1].value.name=="metallic-asteroid-chunk" then crushing=choice end
 end
 assert(crushing)
 put(8,"biter-egg",10)
 assert(not replace(s,8,f,true))
 assert(s.get_slot(8).min==10)
 local data={}
 snapshot(data,c)
 assert(data.before[s.index].filters[8].min==10)
 local function verify(entity,idx,platform)
   local point=entity.get_logistic_point(idx)
   local sec=point.add_section()
   sec.set_slot(1,{value={name="processing-unit",quality="normal"},min=20,max=30,import_from=platform and "nauvis" or nil})
   assert(replace(sec,1,f,true))
   log(entity.type.." "..serpent.line(sec.filters))
   assert(sec.get_slot(1).min==400)
   if platform then assert(sec.get_slot(1).import_from.name=="nauvis") end
   sec.clear_slot(3)
   assert(not sec.get_slot(3).value)
 end
 verify(game.surfaces[1].create_entity{name="character",position={8,8},force=f},member.character_requester)
 local platform=f.create_space_platform{planet="nauvis",starter_pack="space-platform-starter-pack"}
 verify(platform.apply_starter_pack(true),member.space_platform_hub_requester,true)
 log("IA: PASS")
end)



