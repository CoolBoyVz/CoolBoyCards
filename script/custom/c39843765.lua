--S-RANK Urgent Quest!
local s,id=GetID()
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7
local DESTRUCTION_SWORD_SET=SET_DESTRUCTION_SWORD or 0xd6

function s.initial_effect(c)
	--Effect 1: If a "Buster Blader" monster is on field or in GY: Special Summon or send to GY 1 "Destruction Sword" monster from Deck or GY
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.actcon)
	e1:SetTarget(s.acttg)
	e1:SetOperation(s.actop)
	c:RegisterEffect(e1)
	--Effect 2: During your Main Phase: banish this card from GY, target 1 "Destruction Sword" Trap in GY and Set it
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(s.setcost)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
s.listed_series={BUSTER_BLADER_SET,DESTRUCTION_SWORD_SET}

--Check field or GY for a "Buster Blader" monster
function s.bbfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE))
		and c:IsType(TYPE_MONSTER)
		and c:IsSetCard(BUSTER_BLADER_SET)
end
function s.actcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.bbfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,nil)
end
function s.dsmonfilter(c,e,tp,ft)
	return c:IsSetCard(DESTRUCTION_SWORD_SET) and c:IsType(TYPE_MONSTER)
		and ((ft>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)) or (c:IsLocation(LOCATION_DECK) and c:IsAbleToGrave()))
end
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<0 then ft=0 end
	if chk==0 then return Duel.IsExistingMatchingCard(s.dsmonfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp,ft) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.actop(e,tp,eg,ep,ev,re,r,rp)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<0 then ft=0 end
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.dsmonfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil,e,tp,ft)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,0)) --str1 in .cdb
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local can_sp=ft>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local can_tg=tc:IsLocation(LOCATION_DECK) and tc:IsAbleToGrave()
	if can_sp and (not can_tg or Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))==0) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	elseif can_tg then
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end

--GY Set effect: banish this card as cost, target 1 "Destruction Sword" Trap in your GY and Set it
function s.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.setfilter(c)
	return c:IsSetCard(DESTRUCTION_SWORD_SET) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.setfilter(chkc) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingTarget(s.setfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectTarget(tp,s.setfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		Duel.SSet(tp,tc)
	end
end