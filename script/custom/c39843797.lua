--Prayers of Parshath
local s,id=GetID()
local PARSHATH_SET=SET_PARSHATH or 0x10a
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	--Activate: Add 1 "Parshath" card (except "Prayers of Parshath") or 1 Counter Trap from Deck to hand,
	--but for the rest of your next 2 turns, Counter Traps or cards with the same name as that card cannot be activated
	--unless "The Sanctuary in the Sky" is on the field.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={PARSHATH_SET}
s.listed_names={CARD_SANCTUARY_IN_THE_SKY,id}

function s.thfilter(c)
	if not c:IsAbleToHand() or c:IsCode(id) then return false end
	return c:IsSetCard(PARSHATH_SET) or (c:IsType(TYPE_TRAP) and c:IsType(TYPE_COUNTER))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,tc)
		local code=tc:GetCode()
		--Apply activation restriction for the rest of this turn + your next 2 turns (unless "The Sanctuary in the Sky" is on the field)
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_CANNOT_ACTIVATE)
		e1:SetTargetRange(1,0)
		e1:SetLabel(code)
		e1:SetCondition(s.actcon)
		e1:SetValue(s.actlimit)
		e1:SetReset(RESET_PHASE|PHASE_END|RESET_SELF_TURN,3)
		Duel.RegisterEffect(e1,tp)
	end
end

--Restriction applies while "The Sanctuary in the Sky" is NOT face-up on either player's field
function s.actcon(e)
	return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY_IN_THE_SKY),e:GetHandlerPlayer(),LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
--Cannot activate Counter Traps or cards with the same name as the added card
function s.actlimit(e,re,tp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_COUNTER) or (rc and rc:IsCode(e:GetLabel()))
end