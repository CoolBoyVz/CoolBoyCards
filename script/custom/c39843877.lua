--Traptrix Aldrobanda
local s,id=GetID()
local SET_TRAPTRIX=0x108a
local SET_HOLE=0x4c

function s.initial_effect(c)
	--Effect 1: If this card is Normal or Special Summoned:
	--You can add up to 2 "Traptrix" monsters or 2 "Hole" Traps from your Deck or GY to your hand (at least 1 from the GY).
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)
	--Effect 2: If this card is in your hand:
	--You can send 1 Set Trap you control to the GY; Special Summon this card.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_TRAPTRIX,SET_HOLE}

function s.lock(e,tp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(_,c) return not c:IsRace(RACE_PLANT|RACE_INSECT) end)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

--Effect 1
function s.thfilter1(c)
	return c:IsSetCard(SET_TRAPTRIX) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.thfilter2(c)
	return c:IsSetCard(SET_HOLE) and c:IsType(TYPE_TRAP) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter1,tp,LOCATION_GRAVE,0,1,nil)
			or Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_GRAVE,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter1),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
	local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter2),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
	local can1=g1:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE)
	local can2=g2:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE)
	if not (can1 or can2) then s.lock(e,tp) return end
	local op=0
	if can1 and can2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,0))
		--Choose Traptrix monsters vs Hole traps
		if Duel.SelectYesNo(tp,HINTMSG_ATOHAND) then op=0 else op=1 end
	elseif can1 then
		op=0
	else
		op=1
	end
	local pool=(op==0) and g1 or g2
	local gy=pool:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local sg=gy:Select(tp,1,1,nil)
	local rem=pool-sg
	if #rem>0 and Duel.SelectYesNo(tp,HINTMSG_ATOHAND) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg2=rem:Select(tp,1,1,nil)
		sg:Merge(sg2)
	end
	if #sg>0 then
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,sg)
	end
	s.lock(e,tp)
end

--Effect 2
function s.cfilter(c)
	return c:IsFacedown() and c:IsType(TYPE_TRAP) and c:IsAbleToGraveAsCost()
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_SZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_SZONE,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	s.lock(e,tp)
end