--Archlord Industria
local s,id=GetID()
local CARD_SANCTUARY_IN_THE_SKY=56433456
local CARD_FOUNTAIN_IN_THE_SKY=92223641

function s.initial_effect(c)
	--Effect 1: If you would Tribute a Fairy monster(s) on the field to activate a card effect,
	--or to Tribute Summon a monster, you can Tribute this card in your hand instead.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_RELEASE_SUM)
	e1:SetRange(LOCATION_HAND)
	e1:SetTargetRange(LOCATION_HAND,0)
	e1:SetCondition(s.exrcon)
	e1:SetValue(s.exrval)
	c:RegisterEffect(e1)
	local e1b=Effect.CreateEffect(c)
	e1b:SetType(EFFECT_TYPE_SINGLE)
	e1b:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1b:SetCode(EFFECT_EXTRA_RELEASE)
	e1b:SetRange(LOCATION_HAND)
	e1b:SetValue(s.exrval)
	c:RegisterEffect(e1b)
	--Effect 2: If this card is Normal Summoned, or if this card is Tributed while you control
	--"The Sanctuary in the Sky" or "The Fountain in the Sky":
	--You can Special Summon 1 Level 5 Fairy monster from your hand or Deck
	--during the next Standby Phase in Defense Position.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_RELEASE)
	c:RegisterEffect(e2b)
end
s.listed_names={CARD_SANCTUARY_IN_THE_SKY,CARD_FOUNTAIN_IN_THE_SKY}

--Effect 1: Allow Tributing this card from hand
function s.exrcon(e)
	return e:GetHandler():IsReleasable()
end
function s.exrval(e,re,r,rp)
	if (r&REASON_SUMMON)~=0 then
		return true
	end
	if (r&REASON_COST)~=0 and re and re:IsActivated() then
		return true
	end
	return false
end

--Effect 2: Only while you control "The Sanctuary in the Sky" or "The Fountain in the Sky"
function s.fieldfilter(c)
	return c:IsFaceup() and c:IsCode(CARD_SANCTUARY_IN_THE_SKY,CARD_FOUNTAIN_IN_THE_SKY)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.fieldfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if Duel.SetPossibleOperationInfo then
		Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
	end
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE|PHASE_STANDBY)
	e1:SetCountLimit(1)
	if Duel.GetCurrentPhase()==PHASE_STANDBY then
		e1:SetLabel(Duel.GetTurnCount())
		e1:SetReset(RESET_PHASE|PHASE_STANDBY,2)
	else
		e1:SetLabel(0)
		e1:SetReset(RESET_PHASE|PHASE_STANDBY)
	end
	e1:SetCondition(s.spcon_sb)
	e1:SetOperation(s.spop_sb)
	Duel.RegisterEffect(e1,tp)
end
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_FAIRY) and c:IsLevel(5)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.spcon_sb(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnCount()~=e:GetLabel()
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp)
end
function s.spop_sb(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end