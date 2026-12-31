--The Agent of Sparkles - Hyperion
local s,id=GetID()
local SET_THE_AGENT=0x44
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	--Effect 1: You can Tribute 1 "The Agent" monster you control; Special Summon this card from your hand.
	--If "The Sanctuary in the Sky" is on the field, you can Tribute 1 monster your opponent controls instead.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--Effect 2: (Quick Effect): You can Special Summon 1 "The Agent" monster from your Deck or GY,
	--except "The Agent of Sparkles - Hyperion", then lose LP equal to that monster's ATK or DEF, whichever is higher.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end
s.listed_series={SET_THE_AGENT}
s.listed_names={CARD_SANCTUARY_IN_THE_SKY,id}

--Effect 1: Tribute 1 "The Agent" you control (or 1 opponent monster if Sanctuary is on the field) as cost
function s.cfilter_own(c,tp)
	return c:IsSetCard(SET_THE_AGENT) and c:IsReleasable() and Duel.GetMZoneCount(tp,c)>0
end
function s.cfilter_opp(c,tp)
	return c:IsReleasable() and Duel.GetMZoneCount(tp,c)>0
end
function s.sancfilter(c)
	return c:IsFaceup() and c:IsCode(CARD_SANCTUARY_IN_THE_SKY)
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local sanc=Duel.IsExistingMatchingCard(s.sancfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	local b1=Duel.IsExistingMatchingCard(s.cfilter_own,tp,LOCATION_MZONE,0,1,nil,tp)
	local b2=sanc and Duel.IsExistingMatchingCard(s.cfilter_opp,tp,0,LOCATION_MZONE,1,nil,tp)
	if chk==0 then return b1 or b2 end
	if b2 and (not b1 or Duel.SelectYesNo(tp,aux.Stringid(id,2))) then --str3 in .cdb
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		local g=Duel.SelectMatchingCard(tp,s.cfilter_opp,tp,0,LOCATION_MZONE,1,1,nil,tp)
		Duel.Release(g,REASON_COST)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		local g=Duel.SelectMatchingCard(tp,s.cfilter_own,tp,LOCATION_MZONE,0,1,1,nil,tp)
		Duel.Release(g,REASON_COST)
	end
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

--Effect 2: Quick Effect Special Summon 1 "The Agent" from Deck or GY, except self, then lose LP = max(ATK, DEF)
function s.spfilter2(c,e,tp)
	return c:IsSetCard(SET_THE_AGENT) and c:IsType(TYPE_MONSTER) and not c:IsCode(id)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		local atk=math.max(0,tc:GetAttack())
		local def=math.max(0,tc:GetDefense())
		local loss=math.max(atk,def)
		if loss>0 then
			Duel.BreakEffect()
			Duel.SetLP(tp,Duel.GetLP(tp)-loss)
		end
	end
end