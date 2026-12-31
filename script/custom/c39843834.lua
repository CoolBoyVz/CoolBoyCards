--Ogdoadic Hatching
local s,id=GetID()
local SET_OGDOADIC=0x163

function s.initial_effect(c)
	--Discard 1 Reptile monster; apply any of these effects up to twice.
	--● Send 1 "Ogdoadic" monster from your Deck to the GY.
	--● Negate the effects of 1 face-up card on the field.
	--● Special Summon 1 Reptile monster from your GY that was sent there this turn.
	--You can only activate 1 "Ogdoadic Hatching" per turn.
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE|CATEGORY_DISABLE|CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={SET_OGDOADIC}

--Cost: Discard 1 Reptile monster
function s.cfilter(c)
	return c:IsRace(RACE_REPTILE) and c:IsType(TYPE_MONSTER) and c:IsDiscardable()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST|REASON_DISCARD)
end

--Bullet 1 filter: "Ogdoadic" monster in Deck
function s.tgfilter(c)
	return c:IsSetCard(SET_OGDOADIC) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
--Bullet 2 filter: Face-up negatable card on field
function s.disfilter(c)
	return c:IsFaceup() and not c:IsDisabled() and c:IsType(TYPE_EFFECT|TYPE_SPELL|TYPE_TRAP)
end
--Bullet 3 filter: Reptile monster in GY sent there this turn
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_REPTILE) and c:IsType(TYPE_MONSTER)
		and c:GetTurnID()==Duel.GetTurnCount()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local b1=Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil)
		local b2=Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler())
		local b3=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		return b1 or b2 or b3
	end
	if Duel.SetPossibleOperationInfo then
		Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
		Duel.SetPossibleOperationInfo(0,CATEGORY_DISABLE,nil,1,0,LOCATION_ONFIELD)
		Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	end
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local applied=0
	for i=1,2 do
		local b1=Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil)
		local b2=Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c)
		local b3=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		if not (b1 or b2 or b3) then break end
		if i==2 and not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then break end --str4 in .cdb
		local ops={}
		local opval={}
		if b1 then
			table.insert(ops,aux.Stringid(id,0)) --str1
			table.insert(opval,1)
		end
		if b2 then
			table.insert(ops,aux.Stringid(id,1)) --str2
			table.insert(opval,2)
		end
		if b3 then
			table.insert(ops,aux.Stringid(id,2)) --str3
			table.insert(opval,3)
		end
		if applied>0 then Duel.BreakEffect() end
		local op=opval[Duel.SelectOption(tp,table.unpack(ops))+1]
		if op==1 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
			if #g>0 then
				Duel.SendtoGrave(g,REASON_EFFECT)
			end
		elseif op==2 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
			local tc=Duel.SelectMatchingCard(tp,s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,c):GetFirst()
			if tc then
				Duel.NegateRelatedChain(tc,RESET_TURN_SET)
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT|RESETS_STANDARD)
				tc:RegisterEffect(e1)
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT|RESETS_STANDARD)
				tc:RegisterEffect(e2)
				if tc:IsType(TYPE_TRAPMONSTER) then
					local e3=Effect.CreateEffect(c)
					e3:SetType(EFFECT_TYPE_SINGLE)
					e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
					e3:SetReset(RESET_EVENT|RESETS_STANDARD)
					tc:RegisterEffect(e3)
				end
			end
		elseif op==3 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
			local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
			if #g>0 then
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			end
		end
		applied=applied+1
	end
end