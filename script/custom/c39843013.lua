--Lord of Flames - Linxuan
local s,id=GetID()
local SET_LORD_OF_FLAMES=0xe6d
s.listed_series={SET_LORD_OF_FLAMES}

function s.initial_effect(c)
	--Xyz Summon: 2 Level 8 FIRE monsters, or using 1 Rank 5 or higher "Lord of Flames" monster you control
	Xyz.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_FIRE),8,2,s.ovfilter,aux.Stringid(id,0))
	c:EnableReviveLimit()
	--During Main Phase, when opponent activates a monster effect on the field: Detach 1 material; destroy 1 monster on the field, and if you do, inflict damage equal to its ATK
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.descon)
	e1:SetCost(s.descost)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	--While this card has material, other "Lord of Flames" monsters you control cannot be destroyed by battle
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetCondition(s.indcon)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
end

function s.ovfilter(c,tp,lc)
	return c:IsFaceup() and c:IsType(TYPE_XYZ,lc,SUMMON_TYPE_XYZ,tp) and c:IsRankAbove(5)
		and c:IsSetCard(SET_LORD_OF_FLAMES,lc,SUMMON_TYPE_XYZ,tp)
end

function s.descon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not Duel.IsMainPhase() or not re:IsActiveType(TYPE_MONSTER) then return false end
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return (loc&LOCATION_MZONE)~=0
end

function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end

function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(nil,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if chk==0 then return #g>0 end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end

function s.desop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local tc=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil):GetFirst()
	if tc and Duel.Destroy(tc,REASON_EFFECT)>0 then
		local atk=math.max(0,tc:GetPreviousAttackOnField())
		Duel.Damage(1-tp,atk,REASON_EFFECT)
	end
end

function s.indcon(e)
	return e:GetHandler():GetOverlayCount()>0
end

function s.indtg(e,c)
	return c~=e:GetHandler() and c:IsSetCard(SET_LORD_OF_FLAMES)
end