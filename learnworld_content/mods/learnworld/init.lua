-- SPDX-License-Identifier: LGPL-2.1-or-later
-- First playable learning mission: addition, with earned building materials.
local form = "learnworld:math"
local pending = {}
local esc = core.formspec_escape
local function new_question(player)
	local a = math.random(1,9)
	local b = math.random(1,10-a)
	local correct = a+b
	local choices = {correct, correct-1, correct+1}
	for i=3,2,-1 do
		local j=math.random(i)
		choices[i],choices[j]=choices[j],choices[i]
	end
	local q = {a=a,b=b,answer=correct,choices=choices,solved=false}
	pending[player:get_player_name()] = q
	return q
end
local function show(player, message)
	local name=player:get_player_name()
	local q=pending[name] or new_question(player)
	local meta=player:get_meta()
	local fs="formspec_version[6]size[12,7]bgcolor[#172A22;true]" ..
		"label[0.6,0.6;초등 저학년 / 수학 건축 미션]" ..
		"label[0.6,1.2;정답을 맞히면 나무 블록 10개를 얻어요.]" ..
		"label[0.6,1.8;완료한 문제: " .. meta:get_int("lw_correct") .. "]" ..
		"style_type[label;font_size=+2]" ..
		"label[0.6,2.65;"..q.a.." + "..q.b.." = ?]"
	if not q.solved then
		for i,v in ipairs(q.choices) do
			fs=fs..("button[%s,3.3;3.4,1;answer_%d;%d]"):format(0.6+(i-1)*3.65,i,v)
		end
	else
		fs=fs.."button[0.6,3.3;5.2,1;next;다음 문제]"
	end
	fs=fs.."label[0.6,4.85;"..esc(message or "나무의 개수를 생각해 보세요.").."]" ..
		"button_exit[0.6,5.7;5.2,0.9;build;건축하러 가기]"
	core.show_formspec(name,form,fs)
end
core.register_craftitem("learnworld:mission_book", {
	description="수학 미션 책",
	inventory_image="default_book.png",
	stack_max=1,
	on_use=function(stack,player) if player then show(player) end return stack end,
	on_secondary_use=function(stack,player) if player then show(player) end return stack end,
	on_place=function(stack,player) if player then show(player) end return stack end,
})
core.register_on_joinplayer(function(player)
	local name=player:get_player_name()
	local inv=player:get_inventory()
	if not inv:contains_item("main","learnworld:mission_book") then
		inv:add_item("main","learnworld:mission_book")
	end
	core.after(1,function()
		local p=core.get_player_by_name(name)
		if p then show(p) end
	end)
end)
core.register_on_leaveplayer(function(player) pending[player:get_player_name()]=nil end)
core.register_on_player_receive_fields(function(player,formname,fields)
	if formname~=form then return false end
	local name=player:get_player_name()
	local q=pending[name]
	if not q then return true end
	if fields.quit or fields.build then return true end
	if fields.next and q.solved then
		new_question(player)
		show(player)
		return true
	end
	if q.solved then return true end
	for i,v in ipairs(q.choices) do
		if fields["answer_"..i] then
			if v==q.answer then
				local inv=player:get_inventory()
				if not inv:room_for_item("main","default:wood 10") then
					show(player,"가방에 빈 공간을 만든 후 다시 도전하세요.")
					return true
				end
				q.solved=true
				inv:add_item("main","default:wood 10")
				local meta=player:get_meta()
				meta:set_int("lw_correct",meta:get_int("lw_correct")+1)
				show(player,"정답! 나무 블록 10개 획득.")
			else
				show(player,"두 수를 하나씩 더해 다시 도전하세요.")
			end
			return true
		end
	end
	return true
end)
core.register_chatcommand("learn", {description="수학 미션 열기",func=function(name)
	local p=core.get_player_by_name(name)
	if p then show(p) end
	return true
end})
