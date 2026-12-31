--Celestial Castiel
local s,id=GetID()
local CARD_SANCTUARY_IN_THE_SKY=56433456
local CARD_GUIDING_ARIADNE=98301564

function s.initial_effect(c)
	--Pendulum Attribute
	if Pendulum and Pendulum.AddProcedure then
		Pendulum.AddProcedure(c)
	else
		aux.EnablePendulumAttribute(c)
	end
	--Pendulum Effect 1: While your other Pendulum Zone has a LIGHT Fairy monster, this card's name becomes "The Sanctuary in the Sky"
	local pe1=Effect.CreateEffect(c)
	pe1:SetType(EFFECT_TYPE_SINGLE)
	pe1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	pe1:SetCode(EFFECT_CHANGE_CODE)
	pe1:SetRange(LOCATION_PZONE)
	pe1:SetCondition(s.namecon)
	pe1:SetValue(CARD_SANCTUARY_IN_THE_SKY)
	c:RegisterEffect(pe1)
	--Pendulum Effect 2: During your Main Phase: Target 1 other card you control; destroy it,
	--and if you do, add 1 Spell that mentions "The Sanctuary in the Sky" from your Deck to your hand
	local pe2=Effect.CreateEffect(c)
	pe2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	pe2:SetCategory(CATEGORY_DESTROY|CATEGORY_TOHAND|CATEGORY_SEARCH)
	pe2:SetType(EFFECT_TYPE_IGNITION)
	pe2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	pe2:SetRange(LOCATION_PZONE)
	pe2:SetCountLimit(1,id)
	pe2:SetTarget(s.destg)
	pe2:SetOperation(s.desop)
	c:RegisterEffect(pe2)
	--Monster Effect: If this card is Summoned: Place this card in your Pendulum Zone;
	--then add 1 "Guiding Ariadne" from your Deck to your hand, then discard 1 card,
	--but you cannot Special Summon monsters from the Extra Deck for the rest of this turn, except LIGHT Fairy monsters.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_HANDES)
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,{id,1})
	e1:SetTarget(s.pztg)
	e1:SetOperation(s.pzop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)
	local e1c=e1:Clone()
	e1c:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e1c)
end
s.listed_names={CARD_SANCTUARY_IN_THE_SKY,CARD_GUIDING_ARIADNE}

--Pendulum Effect 1: Other Pendulum Zone contains a LIGHT Fairy monster
function s.namecon(e)
	local c=e:GetHandler()
	local tp=e:GetHandlerPlayer()
	local oc=Duel.GetFieldCard(tp,LOCATION_PZONE,0)
	if oc==c then oc=Duel.GetFieldCard(tp,LOCATION_PZONE,1) end
	return oc and oc:IsFaceup() and oc:IsAttribute(ATTRIBUTE_LIGHT) and oc:IsRace(RACE_FAIRY)
end

--Pendulum Effect 2: Target 1 other card you control; destroy it, and if you do, add 1 Spell that mentions "The Sanctuary in the Sky" from Deck to hand
function s.thfilter(c)
	return c:IsType(TYPE_SPELL) and c.ListsCode and c:ListsCode(CARD_SANCTUARY_IN_THE_SKY) and c:IsAbleToHand()
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsControler(tp) and chkc:IsOnField() and chkc~=c end
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,0,1,c)
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,0,1,1,c)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end

--Monster Effect: If Summoned -> Place in Pendulum Zone, add "Guiding Ariadne", discard 1, lock ED to LIGHT Fairy
function s.arfilter(c)
	return c:IsCode(CARD_GUIDING_ARIADNE) and c:IsAbleToHand()
end
function s.pztg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckPendulumZones(tp)
		and Duel.IsExistingMatchingCard(s.arfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end
function s.pzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not Duel.CheckPendulumZones(tp) then return end
	if Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,s.arfilter,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,g)
			Duel.ShuffleHand(tp)
			Duel.BreakEffect()
			Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT|REASON_DISCARD)
		end
	end
	--Extra Deck Special Summon restriction for the rest of this turn: only LIGHT Fairy monsters
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not (c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_FAIRY))
end