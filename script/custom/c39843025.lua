--Swords of Blazing Hell
local s,id=GetID()
local SET_LORD_OF_FLAMES=0xe6d
s.listed_series={SET_LORD_OF_FLAMES}

function s.initial_effect(c)
	--Discard 1 to 3 FIRE monsters; inflict 500 damage per discarded monster, then if activated while controlling a "Lord of Flames" Xyz or Link-2+ monster, Special Summon 1 of them with effects negated
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

function s.cfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsDiscardable()
end

function s.cndfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_LORD_OF_FLAMES)
		and (c:IsType(TYPE_XYZ) or (c:IsType(TYPE_LINK) and c:GetLink()>=2))
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND,0,1,3,e:GetHandler())
	local ct=Duel.SendtoGrave(g,REASON_COST+REASON_DISCARD)
	e:SetLabel(ct)
	if e:GetLabelObject() then
		e:GetLabelObject():DeleteGroup()
	end
	g:KeepAlive()
	e:SetLabelObject(g)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local ct=e:GetLabel()
	local cond=Duel.IsExistingMatchingCard(s.cndfilter,tp,LOCATION_MZONE,0,1,nil) and 1 or 0
	e:SetLabel(ct,cond)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,ct*500)
	if cond==1 then
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetLabelObject(),1,tp,LOCATION_GRAVE)
	end
end

function s.spfilter(c,e,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local ct,cond=e:GetLabel()
	local g=e:GetLabelObject()
	Duel.Damage(1-tp,ct*500,REASON_EFFECT)
	if cond==1 and g and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		local sg=g:Filter(aux.NecroValleyFilter(s.spfilter),nil,e,tp)
		if #sg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local tc=sg:Select(tp,1,1,nil):GetFirst()
			if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
				local e2=Effect.CreateEffect(e:GetHandler())
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2)
			end
			Duel.SpecialSummonComplete()
		end
	end
end