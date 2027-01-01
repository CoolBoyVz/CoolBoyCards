--Parshath, Sage of the Sky
local s,id=GetID()
local SET_PARSHATH=0x10a
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	--Pendulum Attribute
	if Pendulum and Pendulum.AddProcedure then
		Pendulum.AddProcedure(c)
	else
		aux.EnablePendulumAttribute(c)
	end
	--Pendulum Effect: You can pay 1000 LP; add 1 "Parshath" card from your Deck to your hand.
	--If "The Sanctuary in the Sky" is on the field or in the GY, you can add 1 Counter Trap Card instead.
	--You can only use this effect of "Parshath, Sage of the Sky" once per turn.
	local pe1=Effect.CreateEffect(c)
	pe1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	pe1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	pe1:SetType(EFFECT_TYPE_IGNITION)
	pe1:SetRange(LOCATION_PZONE)
	pe1:SetCountLimit(1,id)
	pe1:SetCost(s.thcost)
	pe1:SetTarget(s.thtg)
	pe1:SetOperation(s.thop)
	c:RegisterEffect(pe1)
	--Monster Effect 1: If "The Sanctuary in the Sky" is on the field, this card's ATK becomes 2300.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_SET_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.atkcon)
	e1:SetValue(2300)
	c:RegisterEffect(e1)
	--Monster Effect 2: If this card attacks a Defense Position monster, inflict piercing battle damage.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_PIERCE)
	c:RegisterEffect(e2)
	--Monster Effect 3: If this card is destroyed: You can place this card in your Pendulum Zone.
	--You can only activate this effect if you control "The Sanctuary in the Sky" on your field.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(s.pencon)
	e3:SetTarget(s.pentg)
	e3:SetOperation(s.penop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_PARSHATH}
s.listed_names={CARD_SANCTUARY_IN_THE_SKY}

--Pendulum Effect: Pay 1000 LP; add 1 "Parshath" card (or 1 Counter Trap if Sanctuary is on field/GY)
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	Duel.PayLPCost(tp,1000)
end
function s.sanc_on_field_or_gy(tp)
	return Duel.IsEnvironment(CARD_SANCTUARY_IN_THE_SKY,tp,LOCATION_ONFIELD|LOCATION_GRAVE)
		or Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY_IN_THE_SKY),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		or Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,CARD_SANCTUARY_IN_THE_SKY)
end
function s.thfilter(c,sanc)
	return c:IsAbleToHand() and (c:IsSetCard(SET_PARSHATH) or (sanc and c:IsType(TYPE_COUNTER)))
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local sanc=s.sanc_on_field_or_gy(tp)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,sanc) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local sanc=s.sanc_on_field_or_gy(tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,sanc)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--Monster Effect 1: "The Sanctuary in the Sky" is on the field -> ATK becomes 2300
function s.atkcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.IsEnvironment(CARD_SANCTUARY_IN_THE_SKY,tp,LOCATION_ONFIELD)
		or Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY_IN_THE_SKY),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end

--Monster Effect 3: Destroyed while you control "The Sanctuary in the Sky" -> place in Pendulum Zone
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
		and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY_IN_THE_SKY),tp,LOCATION_ONFIELD,0,1,nil)
end
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) then
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end