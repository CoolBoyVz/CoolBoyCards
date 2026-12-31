--Jury of the Agent's - Pluto
local s,id=GetID()
local SET_THE_AGENT=0x44
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	--Effect 1: Banish this card from your hand; this turn, you can Normal Summon 1 "The Agent" monster,
	--in addition to your Normal Summon/Set. (You can only gain this effect once per turn.)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.nscon)
	e1:SetCost(aux.bfgcost)
	e1:SetOperation(s.nsop)
	c:RegisterEffect(e1)
	--Effect 2: You can Tribute this card; gain 1000 LP.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(s.lpcost)
	e2:SetTarget(s.lptg)
	e2:SetOperation(s.lpop)
	c:RegisterEffect(e2)
	--Effect 3: If this card is Tributed or banished to activate a Fairy monster's effect (except its own):
	--You can add from your Deck or GY to your hand, 1 "The Agent" monster or,
	--if "The Sanctuary in the Sky" is on the field, you can Special Summon that monster instead.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3)) --str4 in .cdb
	e3:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_RELEASE)
	e3:SetCountLimit(1,{id,2})
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	local e3b=e3:Clone()
	e3b:SetCode(EVENT_REMOVE)
	c:RegisterEffect(e3b)
end
s.listed_series={SET_THE_AGENT}
s.listed_names={CARD_SANCTUARY_IN_THE_SKY}

--Effect 1: Gain 1 extra Normal Summon for "The Agent" this turn (only once per turn)
function s.nscon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFlagEffect(tp,id)==0
end
function s.nsop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,id)~=0 then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	e1:SetTargetRange(LOCATION_HAND|LOCATION_MZONE,0)
	e1:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,SET_THE_AGENT))
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
end

--Effect 2: Tribute this card; gain 1000 LP
function s.lpcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	Duel.Release(c,REASON_COST)
end
function s.lptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1000)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1000)
end
function s.lpop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Recover(p,d,REASON_EFFECT)
end

--Effect 3: Tributed or banished to activate a Fairy monster's effect (except its own)
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_COST)
		and re and re:IsActiveType(TYPE_MONSTER) and re:IsActivated()
		and re:GetHandler():IsRace(RACE_FAIRY)
		and re:GetHandler()~=c
end
function s.sancfilter(c)
	return c:IsFaceup() and c:IsCode(CARD_SANCTUARY_IN_THE_SKY)
end
function s.thfilter(c,e,tp,sanc)
	if not (c:IsSetCard(SET_THE_AGENT) and c:IsType(TYPE_MONSTER)) then return false end
	return c:IsAbleToHand()
		or (sanc and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false))
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local sanc=Duel.IsExistingMatchingCard(s.sancfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp,sanc) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
	if sanc and Duel.SetPossibleOperationInfo then
		Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
	end
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local sanc=Duel.IsExistingMatchingCard(s.sancfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp,sanc):GetFirst()
	if not tc then return end
	local can_sp=sanc and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local can_th=tc:IsAbleToHand()
	if can_sp and (not can_th or Duel.SelectYesNo(tp,aux.Stringid(id,4))) then --str5 in .cdb
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	elseif can_th then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	end
end