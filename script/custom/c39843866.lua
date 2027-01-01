--Tenkabito Shien of the Six Samurai
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local SET_SHIEN=0x20
local COUNTER_BUSHIDO=0x3

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Synchro Summon: 1 Warrior Tuner + 1+ non-Tuner Warrior monsters
	Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_WARRIOR),1,1,Synchro.NonTuner(Card.IsRace,RACE_WARRIOR),1,99)
	--● 1+: Once per turn, when your Warrior monster destroys an opponent's monster by battle:
	--You can add 1 "Six Samurai" or "Shien" card from your Deck to your hand.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DESTROYING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--● 2+: This card is unaffected by your opponent's monster effects.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.ctcon(2))
	e2:SetValue(s.efilter)
	c:RegisterEffect(e2)
	--● 4+: Your opponent cannot activate the effects of cards in the GY.
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,1)
	e3:SetCondition(s.ctcon(4))
	e3:SetValue(s.aclimit)
	c:RegisterEffect(e3)
	--● 6+: Once per turn, when your opponent activates a Spell/Trap Card or effect (Quick Effect):
	--You can remove 2 Bushido Counters from your field; negate the activation, and if you do, destroy that card.
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e4:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(s.negcon)
	e4:SetCost(s.negcost)
	e4:SetTarget(s.negtg)
	e4:SetOperation(s.negop)
	c:RegisterEffect(e4)
end
s.listed_series={SET_SIX_SAMURAI,SET_SHIEN}

function s.ctcon(ct)
	return function(e)
		return Duel.GetCounter(e:GetHandlerPlayer(),1,0,COUNTER_BUSHIDO)>=ct
	end
end

--● 1+: Warrior destroys opponent's monster by battle -> add "Six Samurai" or "Shien" card
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetCounter(tp,1,0,COUNTER_BUSHIDO)<1 then return false end
	local rc=eg:GetFirst()
	return rc and rc:IsControler(tp) and rc:IsRace(RACE_WARRIOR) and rc:IsRelateToBattle()
end
function s.thfilter(c)
	return (c:IsSetCard(SET_SIX_SAMURAI) or c:IsSetCard(SET_SHIEN)) and c:IsAbleToHand()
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

--● 2+: Unaffected by opponent's monster effects
function s.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActiveType(TYPE_MONSTER)
end

--● 4+: Opponent cannot activate effects of cards in the GY
function s.aclimit(e,re,tp)
	return re:GetActivateLocation()==LOCATION_GRAVE
end

--● 6+: Negate Spell/Trap activation or effect
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetCounter(tp,1,0,COUNTER_BUSHIDO)>=6
		and rp==1-tp and re:IsActiveType(TYPE_SPELL|TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,COUNTER_BUSHIDO,2,REASON_COST) end
	Duel.RemoveCounter(tp,1,0,COUNTER_BUSHIDO,2,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local rc=re:GetHandler()
	if rc:IsDestructable() and rc:IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Destroy(eg,REASON_EFFECT)
	end
end