--Battlewasp - SpearBee Assaulter
local s,id=GetID()
local BATTLEWASP_SET=SET_BATTLEWASP or 0x12f

function s.initial_effect(c)
	--Effect 1: When Special Summoned by the effect of a "Battlewasp" card:
	--Add 1 Level 4 or lower "Battlewasp" monster OR 1 Spell/Trap that mentions "Battlewasp" from Deck to hand
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--Effect 2: Banish this card from your GY, then target 1 "Battlewasp" monster you control;
	--if it attacks a Defense Position monster, inflict piercing battle damage
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.pctg)
	e2:SetOperation(s.pcop)
	c:RegisterEffect(e2)
end
s.listed_series={BATTLEWASP_SET}

--Effect 1: Triggered by ANY "Battlewasp" card's effect (Monster, Spell, or Trap)
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:GetHandler():IsSetCard(BATTLEWASP_SET)
end
function s.thfilter(c)
	if not c:IsAbleToHand() then return false end
	if c:IsType(TYPE_MONSTER) then
		return c:IsSetCard(BATTLEWASP_SET) and c:IsLevelBelow(4)
	end
	if c:IsType(TYPE_SPELL|TYPE_TRAP) then
		return c:IsSetCard(BATTLEWASP_SET) or (c.ListsSeries and c:ListsSeries(BATTLEWASP_SET))
	end
	return false
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--Effect 2: Banish from GY, target 1 face-up "Battlewasp" monster you control to grant piercing
function s.pcfilter(c)
	return c:IsFaceup() and c:IsSetCard(BATTLEWASP_SET)
end
function s.pctg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.pcfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.pcfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.pcfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.pcop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_PIERCE)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end