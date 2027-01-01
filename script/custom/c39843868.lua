--Six Samurai Emblem
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local SET_SIX_STRIKE=0x1b1
local COUNTER_BUSHIDO=0x3

function s.initial_effect(c)
	c:EnableCounterPermit(COUNTER_BUSHIDO)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--Each time a "Six Samurai" monster(s) is Normal or Special Summoned, place 2 Bushido Counters on this card.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_SZONE)
	e1:SetOperation(s.ctop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)
	--● 4 Counters: Special Summon 1 "Six Samurai" monster from your hand with a different Attribute than monsters you control.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCost(s.ctcost(4))
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--● 6 Counters: Until the end of the next turn, "Six Samurai" monster(s) you control cannot be targeted by card effects.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(s.ctcost(6))
	e3:SetOperation(s.tgop)
	c:RegisterEffect(e3)
	--● 8 Counters: Set 1 "Six Strike" Spell/Trap or a Spell/Trap that mentions "Six Samurai" from your Deck or GY to your field.
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCost(s.ctcost(8))
	e4:SetTarget(s.settg)
	e4:SetOperation(s.setop)
	c:RegisterEffect(e4)
end
s.listed_series={SET_SIX_SAMURAI,SET_SIX_STRIKE}
s.counter_place_list={COUNTER_BUSHIDO}

--Place 2 Bushido Counters each time a "Six Samurai" monster(s) is Normal or Special Summoned
function s.ctfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI)
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	if eg:IsExists(s.ctfilter,1,nil) then
		e:GetHandler():AddCounter(COUNTER_BUSHIDO,2)
	end
end

function s.ctcost(ct)
	return function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,COUNTER_BUSHIDO,ct,REASON_COST) end
		Duel.RemoveCounter(tp,1,0,COUNTER_BUSHIDO,ct,REASON_COST)
	end
end

--● 4 Counters: Special Summon 1 "Six Samurai" monster from hand with a different Attribute than monsters you control
function s.controlled_attr(tp)
	local attr=0
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	for tc in aux.Next(g) do
		attr=attr|tc:GetAttribute()
	end
	return attr
end
function s.spfilter(c,e,tp,attr)
	return c:IsSetCard(SET_SIX_SAMURAI) and c:IsType(TYPE_MONSTER)
		and (c:GetAttribute()&attr)==0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local attr=s.controlled_attr(tp)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp,attr) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local attr=s.controlled_attr(tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp,attr)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--● 6 Counters: Until the end of the next turn, "Six Samurai" monsters you control cannot be targeted by card effects
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,3)) --str4 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE|EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,SET_SIX_SAMURAI))
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE|PHASE_END,2)
	Duel.RegisterEffect(e1,tp)
end

--● 8 Counters: Set 1 "Six Strike" S/T or S/T mentioning "Six Samurai" from Deck or GY
function s.setfilter(c)
	local lists_six=(c.ListsArchetype and c:ListsArchetype(SET_SIX_SAMURAI))
		or (aux.IsSetNameListed and aux.IsSetNameListed(c,SET_SIX_SAMURAI))
	return c:IsType(TYPE_SPELL|TYPE_TRAP) and (c:IsSetCard(SET_SIX_STRIKE) or c:IsSetCard(SET_SIX_SAMURAI) or lists_six)
		and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SSet(tp,g:GetFirst())
	end
end