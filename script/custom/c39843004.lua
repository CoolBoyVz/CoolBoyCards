--Flame Awakening
local s,id=GetID()
local SET_LORD_OF_FLAMES=0xe6d
s.listed_series={SET_LORD_OF_FLAMES}

function s.initial_effect(c)
	--Reveal 1 Rank 6 or lower "Lord of Flames" Xyz Monster; Special Summon 2 monsters from GY, match their Levels, and Xyz Summon it
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

function s.spfilter(c,e,tp)
	return c:IsSetCard(SET_LORD_OF_FLAMES) and c:IsType(TYPE_MONSTER) and c:HasLevel()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.xyzfilter(xyz,c,mg)
	if not (xyz:IsSetCard(SET_LORD_OF_FLAMES) and xyz:IsType(TYPE_XYZ) and xyz:IsRankBelow(6) and not xyz:IsPublic()) then
		return false
	end
	local rk=xyz:GetRank()
	local effs={}
	for tc in aux.Next(mg) do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(rk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1,true)
		table.insert(effs,e1)
	end
	local res=xyz:IsXyzSummonable(nil,mg,2,2)
	for _,eff in ipairs(effs) do
		eff:Reset()
	end
	return res
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT)
			or Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return false end
		local mg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
		return #mg>=2 and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,c,mg)
	end
	local mg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
	local xyz=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,c,mg):GetFirst()
	Duel.ConfirmCards(1-tp,xyz)
	e:SetLabelObject(xyz)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,LOCATION_GRAVE+LOCATION_EXTRA)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local xyz=e:GetLabelObject()
	if xyz and xyz:IsLocation(LOCATION_EXTRA)
		and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 then
		local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
		if #mg>=2 then
			local rk=xyz:GetRank()
			local effs={}
			for tc in aux.Next(mg) do
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE)
				e1:SetCode(EFFECT_CHANGE_LEVEL)
				e1:SetValue(rk)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1,true)
				table.insert(effs,e1)
			end
			local g=aux.SelectUnselectGroup(mg,e,tp,2,2,function(sg) return xyz:IsXyzSummonable(sg,sg,2,2) end,1,tp,HINTMSG_SPSUMMON)
			for _,eff in ipairs(effs) do
				eff:Reset()
			end
			if #g==2 then
				for tc in aux.Next(g) do
					Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
					local e1=Effect.CreateEffect(c)
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_DISABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e1)
					local e2=Effect.CreateEffect(c)
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetCode(EFFECT_DISABLE_EFFECT)
					e2:SetValue(RESET_TURN_SET)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e2)
					local e3=Effect.CreateEffect(c)
					e3:SetType(EFFECT_TYPE_SINGLE)
					e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e3:SetCode(EFFECT_CHANGE_LEVEL)
					e3:SetValue(rk)
					e3:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e3)
				end
				Duel.SpecialSummonComplete()
				if xyz:IsXyzSummonable(g,g,2,2) then
					Duel.BreakEffect()
					Duel.XyzSummon(tp,xyz,g,g,2,2)
				end
			end
		end
	end
	--For the rest of this turn after this card resolves, you cannot Special Summon monsters, except "Lord of Flames" monsters
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e4:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e4:SetTargetRange(1,0)
	e4:SetTarget(s.splimit)
	e4:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e4,tp)
end

function s.splimit(e,c)
	return not c:IsSetCard(SET_LORD_OF_FLAMES)
end