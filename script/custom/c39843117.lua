--Lord of Darkness - Controller of Darkness
local s,id=GetID()
function s.initial_effect(c)
	--Cannot be Normal Summoned/Set; Must be Special Summoned from hand by its own procedure
	c:EnableReviveLimit()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(aux.FALSE)
	c:RegisterEffect(e1)
	--Special Summon procedure (Tribute 3 monsters OR banish 5 "Lord of Darkness" monsters with different names from GY)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--Negate the effects of face-up monsters while your opponent controls them
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_DISABLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_DISABLE_EFFECT)
	c:RegisterEffect(e4)
	--Negate opponent's monster effect activated off the field and equip that monster to this card (Max 2)
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,3))
	e5:SetCategory(CATEGORY_NEGATE+CATEGORY_EQUIP)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e5:SetCode(EVENT_CHAINING)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,id)
	e5:SetCondition(s.negcon)
	e5:SetTarget(s.negtg)
	e5:SetOperation(s.negop)
	c:RegisterEffect(e5)
	--Gains ATK equal to the ATK of monsters equipped to it by this effect
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e6:SetCode(EFFECT_UPDATE_ATTACK)
	e6:SetRange(LOCATION_MZONE)
	e6:SetValue(s.atkval)
	c:RegisterEffect(e6)
end
s.listed_series={0xe0d}
function s.relcheck(sg,e,tp,mg)
	return Duel.GetMZoneCount(tp,sg)>0
end
function s.gyfilter(c)
	return c:IsSetCard(0xe0d) and c:IsMonster() and c:IsAbleToRemoveAsCost()
end
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local rg1=Duel.GetReleaseGroup(tp)
	local b1=#rg1>=3 and aux.SelectUnselectGroup(rg1,e,tp,3,3,s.relcheck,0)
	local rg2=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil)
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and rg2:GetClassCount(Card.GetCode)>=5
	return b1 or b2
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local rg1=Duel.GetReleaseGroup(tp)
	local b1=#rg1>=3 and aux.SelectUnselectGroup(rg1,e,tp,3,3,s.relcheck,0)
	local rg2=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil)
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and rg2:GetClassCount(Card.GetCode)>=5
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
	elseif b1 then
		op=0
	else
		op=1
	end
	local g=nil
	if op==0 then
		g=aux.SelectUnselectGroup(rg1,e,tp,3,3,s.relcheck,1,tp,HINTMSG_RELEASE,nil,nil,true)
	else
		g=aux.SelectUnselectGroup(rg2,e,tp,5,5,aux.dncheck,1,tp,HINTMSG_REMOVE,nil,nil,true)
	end
	if g and #g>0 then
		g:KeepAlive()
		e:SetLabel(op)
		e:SetLabelObject(g)
		return true
	end
	return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	if e:GetLabel()==0 then
		Duel.Release(g,REASON_COST)
	else
		Duel.Remove(g,POS_FACEUP,REASON_COST)
	end
	g:DeleteGroup()
end
function s.eqfilter(c)
	return c:GetFlagEffect(id)>0
end
function s.can_equip_activating(rc,re,ev)
	if not rc or rc:IsForbidden() then return false end
	if rc:IsRelateToChain(ev) then return true end
	return rc:IsLocation(LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)
		and rc:IsReason(REASON_COST) and rc:GetReasonEffect()==re
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp and re:IsActiveType(TYPE_MONSTER)
		and (re:GetActivateLocation()&LOCATION_ONFIELD)==0
		and Duel.IsChainNegatable(ev)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and c:GetEquipGroup():FilterCount(s.eqfilter,nil)<2 end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local rc=re:GetHandler()
	if s.can_equip_activating(rc,re,ev) then
		Duel.SetOperationInfo(0,CATEGORY_EQUIP,rc,1,0,0)
	end
end
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	if Duel.NegateActivation(ev) and s.can_equip_activating(rc,re,ev)
		and c:IsFaceup() and c:IsRelateToEffect(e)
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and c:GetEquipGroup():FilterCount(s.eqfilter,nil)<2 then
		if Duel.Equip(tp,rc,c,true) then
			rc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(s.eqlimit)
			rc:RegisterEffect(e1)
		end
	end
end
function s.atkval(e,c)
	local g=c:GetEquipGroup():Filter(s.eqfilter,nil)
	return g:GetSum(function(tc) return math.max(0,tc:GetTextAttack()) end)
end