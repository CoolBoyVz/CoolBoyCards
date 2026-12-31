--Reflection of the Agents
local s,id=GetID()
local SET_THE_AGENT=0x44
local SET_HYPERION=0x16f
local CARD_MYSTICAL_SHINE_BALL=39552864
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	--Equip procedure: can only be equipped to "The Agent", "Hyperion", or "Mystical Shine Ball"
	aux.AddEquipProcedure(c,nil,s.eqfilter)
	--Effect 1: Once per turn: Send 1 "The Agent" or "Hyperion" monster from your Deck to the GY;
	--the equipped monster gains ATK equal to the original ATK of the sent monster until the end of this turn.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.atkcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	--Effect 2: Once per turn, when your opponent activates a card or effect (Quick Effect):
	--Send 1 "Mystical Shine Ball" from your hand or field to the GY, or,
	--if "The Sanctuary in the Sky" is on the field or in the GYs, banish 1 "Mystical Shine Ball" from your GY instead;
	--negate that activation, and if you do, destroy it.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.negcon)
	e3:SetCost(s.negcost)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_THE_AGENT,SET_HYPERION}
s.listed_names={CARD_MYSTICAL_SHINE_BALL,CARD_SANCTUARY_IN_THE_SKY}

--Equip target filter
function s.eqfilter(c)
	return c:IsSetCard(SET_THE_AGENT) or c:IsSetCard(SET_HYPERION) or c:IsCode(CARD_MYSTICAL_SHINE_BALL)
end

--Effect 1: Send 1 "The Agent" or "Hyperion" monster from Deck to GY as cost
function s.tgfilter(c)
	return (c:IsSetCard(SET_THE_AGENT) or c:IsSetCard(SET_HYPERION))
		and c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
end
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	Duel.SendtoGrave(tc,REASON_COST)
	e:SetLabel(math.max(0,tc:GetTextAttack()))
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEquipTarget()~=nil end
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if c:IsRelateToEffect(e) and ec and ec:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(e:GetLabel())
		e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
		ec:RegisterEffect(e1)
	end
end

--Effect 2: Opponent activates a card or effect
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		and Duel.IsChainNegatable(ev)
end
function s.sancfilter(c)
	return c:IsCode(CARD_SANCTUARY_IN_THE_SKY) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
function s.cfilter_hg(c)
	return c:IsCode(CARD_MYSTICAL_SHINE_BALL) and c:IsAbleToGraveAsCost()
		and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
function s.cfilter_gy(c)
	return c:IsCode(CARD_MYSTICAL_SHINE_BALL) and c:IsAbleToRemoveAsCost()
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local sanc=Duel.IsExistingMatchingCard(s.sancfilter,tp,LOCATION_ONFIELD|LOCATION_GRAVE,LOCATION_ONFIELD|LOCATION_GRAVE,1,nil)
	local b1=Duel.IsExistingMatchingCard(s.cfilter_hg,tp,LOCATION_HAND|LOCATION_MZONE,0,1,nil)
	local b2=sanc and Duel.IsExistingMatchingCard(s.cfilter_gy,tp,LOCATION_GRAVE,0,1,nil)
	if chk==0 then return b1 or b2 end
	if b2 and (not b1 or Duel.SelectYesNo(tp,aux.Stringid(id,2))) then --str3 in .cdb
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,s.cfilter_gy,tp,LOCATION_GRAVE,0,1,1,nil)
		Duel.Remove(g,POS_FACEUP,REASON_COST)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local g=Duel.SelectMatchingCard(tp,s.cfilter_hg,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,nil)
		Duel.SendtoGrave(g,REASON_COST)
	end
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Destroy(eg,REASON_EFFECT)
	end
end