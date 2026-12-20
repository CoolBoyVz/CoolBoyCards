--Aroma Lamp
local s,id=GetID()
local AROMA_SET=SET_AROMA or 0xc9
local CARD_HUMID_WINDS=92266279
local CARD_DRIED_WINDS=15177750
local CARD_BLESSED_WINDS=52248570

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Link Summon: 1 "Aroma" monster
	if Link and Link.AddProcedure then
		Link.AddProcedure(c,s.matfilter,1,1)
	else
		aux.AddLinkProcedure(c,s.matfilter,1,1)
	end
	--You take no battle damage from battles involving this card
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	--Once per turn, if a Plant monster is Normal or Special Summoned to a zone this card points to: Gain 500 LP
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.reccon)
	e2:SetTarget(s.rectg)
	e2:SetOperation(s.recop)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2b)
	--During the End Phase, if your LP is higher than your opponent's: Set 1 "Humid Winds", "Dried Winds", or "Blessed Winds" from Deck
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE|PHASE_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.setcon)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
end
s.listed_series={AROMA_SET}
s.listed_names={CARD_HUMID_WINDS,CARD_DRIED_WINDS,CARD_BLESSED_WINDS}

--Link Material: 1 "Aroma" monster
function s.matfilter(c,lc,sumtype,tp)
	return c:IsSetCard(AROMA_SET,lc,sumtype,tp)
end

--Effect 2: Plant monster Normal or Special Summoned to a zone this card points to
function s.cfilter(c,lg)
	return c:IsFaceup() and c:IsRace(RACE_PLANT) and lg:IsContains(c)
end
function s.reccon(e,tp,eg,ep,ev,re,r,rp)
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(s.cfilter,1,nil,lg)
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(500)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,500)
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Recover(p,d,REASON_EFFECT)
end

--Effect 3: End Phase Set if your LP > opponent's LP
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetLP(tp)>Duel.GetLP(1-tp)
end
function s.setfilter(c)
	return c:IsCode(CARD_HUMID_WINDS,CARD_DRIED_WINDS,CARD_BLESSED_WINDS) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SSet(tp,g)
	end
end