--Aromaseraphy Fresh Heracleum
local s,id=GetID()
local AROMA_SET=SET_AROMA or 0xc9
local CARD_AROMA_GARDEN=05050644
local CARD_AROMA_GARDENING=29189613

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Synchro Summon: 1 Tuner + 1+ non-Tuner monsters
	if Synchro and Synchro.AddProcedure then
		Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
	else
		aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	end
	--Effect 1: If a Plant Synchro Monster(s) you control would leave the field by a card effect, you can gain 800 LP instead
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EFFECT_SEND_REPLACE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.reptg)
	e1:SetValue(s.repval)
	e1:SetOperation(s.repop)
	c:RegisterEffect(e1)
	--Effect 2: If you gain LP: Special Summon 1 "Aroma" Tuner or Flip monster from your Deck
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_RECOVER)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--Effect 3: If your LP is higher than your opponent's: Set 1 "Aroma Garden" or "Aroma Gardening" directly from your Deck
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,{id,2})
	e3:SetCondition(s.setcon)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
end
s.listed_series={AROMA_SET}
s.listed_names={CARD_AROMA_GARDEN,CARD_AROMA_GARDENING}

--Effect 1: Leave-field replacement for Plant Synchro Monster(s) you control
function s.repfilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup()
		and c:IsRace(RACE_PLANT) and c:IsType(TYPE_SYNCHRO)
		and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
		and c:GetDestination()~=LOCATION_MZONE
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return eg:IsExists(s.repfilter,1,nil,tp) end
	if Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,0)) then
		return true
	end
	return false
end
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Recover(tp,800,REASON_EFFECT)
end

--Effect 2: If you gain LP -> Special Summon 1 "Aroma" Tuner or Flip monster from Deck
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and ev>0
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(AROMA_SET) and (c:IsType(TYPE_TUNER) or c:IsType(TYPE_FLIP))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--Effect 3: If your LP > opponent's -> Set 1 "Aroma Garden" or "Aroma Gardening" directly from Deck
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetLP(tp)>Duel.GetLP(1-tp)
end
function s.setfilter(c,tp)
	if not c:IsCode(CARD_AROMA_GARDEN,CARD_AROMA_GARDENING) or not c:IsSSetable() then
		return false
	end
	if c:IsType(TYPE_FIELD) then
		return true
	end
	return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
	if #g>0 then
		Duel.SSet(tp,g)
	end
end