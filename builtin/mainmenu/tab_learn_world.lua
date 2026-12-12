-- Learn World learning category navigation prototype.
-- SPDX-License-Identifier: LGPL-2.1-or-later
local groups = {
	{ title = "유아반", subtitle = "한글 · 숫자 · 알파벳", color = "#446B48", subjects = {"한글", "숫자", "알파벳", "파닉스", "색깔", "도형"} },
	{ title = "초등 저학년", subtitle = "1~3학년", color = "#355F85", subjects = {"국어", "수학", "영어", "파닉스", "과학", "기초 한자"} },
	{ title = "초등 고학년", subtitle = "4~6학년", color = "#896439", subjects = {"국어", "수학", "영어", "과학", "사회", "한국사", "한자"} },
	{ title = "자격증반", subtitle = "필기 및 급수시험", color = "#63527F", subjects = {"DIAT 정보통신상식", "워드프로세서 필기", "컴퓨터활용능력 2급 필기", "컴퓨터활용능력 1급 필기", "한국사능력검정시험 기본", "한국사능력검정시험 심화", "한자 급수시험"} },
}
local esc = core.formspec_escape
local function button(x, y, w, h, id, text, color)
	return ("style[%s;bgcolor=%s;textcolor=#FFFFFF;font_size=+2]button[%s,%s;%s,%s;%s;%s]"):format(id, color, x, y, w, h, id, esc(text))
end
local function label(x, y, text)
	return ("label[%s,%s;%s]"):format(x, y, esc(text))
end
local function start_math(data)
	local game = pkgmgr.find_by_gameid("learnworld")
	if not game then data.error = "내장 학습 게임이 없습니다."; return true end
	local worldname = "Learn World Math"
	local function find_world()
		for i,w in ipairs(core.get_worlds()) do
			if w.name == worldname and w.gameid == game.id then return i end
		end
	end
	local index = find_world()
	if not index then
		local err = core.create_world(worldname,game.id,{mg_name="flat",mg_flags="nocaves,nodungeons,light"})
		if err then data.error = err; return true end
		index = find_world()
	end
	if not index then data.error = "학습 월드를 찾을 수 없습니다."; return true end
	core.settings:set("menu_last_game",game.id)
	core.settings:set_bool("creative_mode",false)
	core.settings:set_bool("enable_damage",false)
	core.settings:set_bool("enable_server",false)
	gamedata.selected_world = index
	gamedata.mode = "singleplayer"
	core.start()
	return true
end
local function get_formspec(_, _, data)
	local f = {"box[0,0;15.5,7.1;#192921]", "style_type[label;font_size=+3]",
		label(0.6,0.55,"LEARN WORLD")}
	local group = groups[data.group or 0]
	if not group then
		f[#f+1] = label(0.6,1.2,"학습 카테고리를 선택하세요")
		for i,g in ipairs(groups) do
			local x = 0.6 + ((i-1)%2)*7.25
			local y = 1.85 + math.floor((i-1)/2)*2.1
			f[#f+1] = button(x,y,6.95,1.35,"lw_group_"..i,g.title,g.color)
			f[#f+1] = label(x+0.2,y+1.65,g.subtitle)
		end
		f[#f+1] = label(0.6,6.65,"개발 테스트 버전 · 학습 콘텐츠 준비 중")
	else
		f[#f+1] = button(12.0,0.2,2.9,0.85,"lw_back","뒤로","#4B5A50")
		f[#f+1] = label(0.6,1.2,group.title .. " / 과목 선택")
		if data.subject then
			f[#f+1] = label(0.8,2.3,data.subject)
			if data.group == 2 and data.subject == "수학" then
				f[#f+1] = label(0.8,3.2,data.error or "기초 덧셈으로 건축 재료 얻기")
				f[#f+1] = button(8.05,4.4,6.5,1.05,"lw_play_math","수학 미션 시작",group.color)
			else
				f[#f+1] = label(0.8,3.2,"선택 완료 · 학습 콘텐츠는 아직 개발 중입니다.")
			end
			f[#f+1] = button(0.8,4.4,6.5,1.05,"lw_subject_back","다른 과목 선택",group.color)
		else
			for i,s in ipairs(group.subjects) do
				local x = 0.6 + ((i-1)%2)*7.25
				local y = 1.8 + math.floor((i-1)/2)*1.15
				f[#f+1] = button(x,y,6.95,0.95,"lw_subject_"..i,s,group.color)
			end
		end
	end
	return table.concat(f)
end
local function handle(_, fields, _, data)
	if fields.lw_play_math and data.group == 2 and data.subject == "수학" then
		return start_math(data)
	end
	if fields.lw_back then
		data.group = nil
		data.subject = nil
		return true
	end
	if fields.lw_subject_back then
		data.subject = nil
		return true
	end
	for i,g in ipairs(groups) do
		if fields["lw_group_"..i] then
			data.group = i
			data.subject = nil
			return true
		end
	end
	local group = groups[data.group or 0]
	if group then
		for i,s in ipairs(group.subjects) do
			if fields["lw_subject_"..i] then
				data.subject = s
				data.error = nil
				return true
			end
		end
	end
	return false
end
return {name="learn_world", caption="학습 홈", cbf_formspec=get_formspec,
	cbf_button_handler=handle, on_change=function(event)
		if event == "ENTER" then mm_game_theme.set_engine() end
	end}
