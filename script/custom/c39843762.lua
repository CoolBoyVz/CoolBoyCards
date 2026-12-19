--Destruction Swords Face-off
local s,id=GetID()
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7
local DESTRUCTION_SWORD_SET=SET_DESTRUCTION_SWORD or 0xd6

function s.initial_effect(c)
	--Effect 1: When opponent activates a monster effect while you control a "Buster Blader" monster or "Destruction Sword" card: negate, and if Dragon, banish
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_NEGATE|CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.negcon)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
	--Effect 2: If in GY and you control a "Buster Blader" monster: Set this card, banish when it leaves the field
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
s.listed_series={BUSTER_BLADER_SET,DESTRUCTION_SWORD_SET}

--Control check: face-up "Buster Blader" monster or face-up "Destruction Sword" card
function s.ctrlfilter(c)
	if not c:IsFaceup() then return false end
	return (c:IsType(TYPE_MONSTER) and c:IsSetCard(BUSTER_BLADER_SET))
		or c:IsSetCard(DESTRUCTION_SWORD_SET)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp or not re:IsActiveType(TYPE_MONSTER) or not Duel.IsChainNegatable(ev) then
		return false
	end
	return Duel.IsExistingMatchingCard(s.ctrlfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local rc=re:GetHandler()
	if rc and rc:IsRelateToEffect(re) and rc:IsAbleToRemove() then
		Duel.SetPossibleOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if Duel.NegateActivation(ev) and rc and rc:IsRelateToEffect(re) then
		local is_dragon=rc:IsRace(RACE_DRAGON)
		if not is_dragon and re:IsHasType(EFFECT_TYPE_SINGLE) then
			local loc=rc:GetPreviousLocation()
			if loc==LOCATION_MZONE then
				is_dragon=(rc:GetPreviousRaceOnField()&RACE_DRAGON)==RACE_DRAGON
			end
		end
		if is_dragon and rc:IsAbleToRemove() then
			Duel.BreakEffect()
			Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
		end
	end
end

--GY Set check: face-up "Buster Blader" monster
function s.bbfilter(c)
	return c:IsFaceup() and c:IsSetCard(BUSTER_BLADER_SET) and c:IsType(TYPE_MONSTER)
end
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.bbfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and c:IsSSetable() end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.SSet(tp,c)>0 then
		--Banish it when it leaves the field
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(3300)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
		c:RegisterEffect(e1)
	end
end