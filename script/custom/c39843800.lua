--The Holy Temple in the Sky
local s,id=GetID()
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--This card's name is always treated as "The Sanctuary in the Sky"
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_ALL)
	e1:SetValue(CARD_SANCTUARY_IN_THE_SKY)
	c:RegisterEffect(e1)
	--All battle damage you would receive from a battle involving a Fairy monster is halved
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(1,0)
	e2:SetCondition(s.damcon)
	e2:SetValue(HALF_DAMAGE)
	c:RegisterEffect(e2)
	--While you control a Level 6 LIGHT Fairy monster: you do not pay LP to activate Counter Traps
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_LPCOST_CHANGE)
	e3:SetRange(LOCATION_FZONE)
	e3:SetTargetRange(1,0)
	e3:SetCondition(s.costcon)
	e3:SetValue(s.costchange)
	c:RegisterEffect(e3)
	--While you control a Level 6 LIGHT Fairy monster: you do not have to discard to activate Counter Traps
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EFFECT_DISCARD_COST_CHANGE)
	e4:SetRange(LOCATION_FZONE)
	e4:SetTargetRange(1,0)
	e4:SetCondition(s.costcon)
	c:RegisterEffect(e4)
	--While your LP > opponent's: LIGHT Fairy monsters you control cannot be targeted by opponent's card effects
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetRange(LOCATION_FZONE)
	e5:SetTargetRange(LOCATION_MZONE,0)
	e5:SetCondition(s.protcon)
	e5:SetTarget(s.prottg)
	e5:SetValue(aux.tgoval)
	c:RegisterEffect(e5)
	--While your LP > opponent's: LIGHT Fairy monsters you control cannot be destroyed by opponent's card effects
	local e6=e5:Clone()
	e6:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e6:SetValue(aux.indoval)
	c:RegisterEffect(e6)
end
s.listed_names={CARD_SANCTUARY_IN_THE_SKY}

--Effect 2: Battle involves a Fairy monster
function s.damcon(e)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	return (a and a:IsRace(RACE_FAIRY)) or (d and d:IsRace(RACE_FAIRY))
end

--Effects 3 & 4: Control a face-up Level 6 LIGHT Fairy monster
function s.lv6filter(c)
	return c:IsFaceup() and c:IsLevel(6) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_FAIRY)
end
function s.costcon(e)
	return Duel.IsExistingMatchingCard(s.lv6filter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function s.costchange(e,re,rp,val)
	if re and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_COUNTER) then
		return 0
	end
	return val
end

--Effects 5 & 6: Your LP are higher than your opponent's
function s.protcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.GetLP(tp)>Duel.GetLP(1-tp)
end
function s.prottg(e,c)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_FAIRY)
end