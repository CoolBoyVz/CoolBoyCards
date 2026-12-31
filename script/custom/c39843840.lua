--Kentauros, the Orcust Frame
local s,id=GetID()
local SET_ORCUST=0x11b

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Link Summon: 1 "Orcust" monster, except a Link Monster
	Link.AddProcedure(c,s.matfilter,1,1)
	--Effect 1: Your opponent cannot target this linked card with card effects.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.tgcon)
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	--Effect 2: If you control only DARK monsters, you choose the targets for your opponent's attacks.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_PATRICIAN_OF_DARKNESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,1)
	e2:SetCondition(s.atkcon)
	c:RegisterEffect(e2)
	--Effect 3: If your "Orcust" monster is targeted for an attack, your opponent takes any battle damage
	--you would have taken involving that monster, instead.
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_REFLECT_BATTLE_DAMAGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetTarget(s.reftg)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
s.listed_series={SET_ORCUST}

--Link Material: 1 non-Link "Orcust" monster
function s.matfilter(c,lc,sumtype,tp)
	return c:IsSetCard(SET_ORCUST,lc,sumtype,tp) and not c:IsType(TYPE_LINK,lc,sumtype,tp)
end

--Effect 1: While this card is linked
function s.tgcon(e)
	return e:GetHandler():IsLinked()
end

--Effect 2: Control only DARK monsters
function s.cfilter(c)
	return c:IsFacedown() or not c:IsAttribute(ATTRIBUTE_DARK)
end
function s.atkcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>0
		and not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end

--Effect 3: Any "Orcust" monster you control that is targeted for an attack
function s.reftg(e,c)
	return c:IsFaceup() and c:IsSetCard(SET_ORCUST) and Duel.GetAttackTarget()==c
end