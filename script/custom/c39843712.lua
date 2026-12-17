--SPYRAL Warning
local s,id=GetID()
local CARD_SPYGAL_MISTY=0 -- Replace 0 with SPYGAL Misty's passcode
local SETCODE_SPYGAL=0 -- Optional: replace 0 with a custom "SPYGAL" setcode if used
function s.initial_effect(c)
	--Special Summon 1 "SPYRAL Super Agent" (or 1 "SPYRAL"/"SPYGAL" monster with 1900 or less ATK) from hand, Deck, or GY
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={0xee}
s.listed_names={41091257,CARD_SPYGAL_MISTY}
function s.agentfilter(c)
	return c:IsFaceup() and c:IsCode(41091257)
end
function s.spfilter(c,e,tp,agent)
	return c:IsMonster() and (c:IsCode(41091257)
		or (agent and c:IsAttackBelow(1900) and (c:IsSetCard(0xee) or c:IsCode(CARD_SPYGAL_MISTY)
			or (SETCODE_SPYGAL>0 and c:IsSetCard(SETCODE_SPYGAL)))))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local agent=Duel.IsExistingMatchingCard(s.agentfilter,tp,LOCATION_MZONE,0,1,nil)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp,agent) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		local agent=Duel.IsExistingMatchingCard(s.agentfilter,tp,LOCATION_MZONE,0,1,nil)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp,agent)
		if #g>0 then
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	--During the turn this card is activated, "SPYRAL" monsters you control cannot be targeted by card effects
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.tgtg)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.tgtg(e,c)
	return c:IsFaceup() and c:IsSetCard(0xee)
end