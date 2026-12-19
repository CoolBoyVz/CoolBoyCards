--Buster Blader, Blue-Eyes White Dragon Rider
local s,id=GetID()
local CARD_BB_DESTROYER=86240887 --Buster Blader, the Dragon Destroyer Swordsman
local CARD_BEWD=89631139         --Blue-Eyes White Dragon
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7
local BLUE_EYES_SET=SET_BLUE_EYES or 0xdd

--Helper functions (defined before initial_effect to prevent nil SetValue errors)
function s.fuslimit(e,se,sp,st)
	return (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
function s.tgoval(e,re,rp)
	return rp==1-e:GetHandlerPlayer()
end
function s.indoval(e,re,r,rp)
	return (r&REASON_EFFECT)~=0 and rp==1-e:GetHandlerPlayer()
end
function s.drgfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsRace(RACE_DRAGON)
end
function s.atkval(e,c)
	return Duel.GetMatchingGroupCount(s.drgfilter,e:GetHandlerPlayer(),LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,nil)*1000
end

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Summon: "Buster Blader, the Dragon Destroyer Swordsman" + "Blue-Eyes White Dragon"
	if Fusion and Fusion.AddProcMix then
		Fusion.AddProcMix(c,true,true,CARD_BB_DESTROYER,CARD_BEWD)
	elseif aux.AddFusionProcMix then
		aux.AddFusionProcMix(c,true,true,CARD_BB_DESTROYER,CARD_BEWD)
	else
		aux.AddFusionProcCode2(c,CARD_BB_DESTROYER,CARD_BEWD,true,true)
	end
	--Must be either Fusion Summoned, or Special Summoned by sending the above monsters you control to the GY
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.fuslimit)
	c:RegisterEffect(e0)
	if Fusion and Fusion.AddContactProc then
		Fusion.AddContactProc(c,s.contactfil,s.contactop,s.splimit)
	else
		local e0b=Effect.CreateEffect(c)
		e0b:SetDescription(aux.Stringid(id,0))
		e0b:SetType(EFFECT_TYPE_FIELD)
		e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
		e0b:SetCode(EFFECT_SPSUMMON_PROC)
		e0b:SetRange(LOCATION_EXTRA)
		e0b:SetCondition(s.sprcon)
		e0b:SetTarget(s.sprtg)
		e0b:SetOperation(s.sprop)
		c:RegisterEffect(e0b)
	end
	--Cannot be targeted by opponent's card effects
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.tgoval)
	c:RegisterEffect(e1)
	--Cannot be destroyed by opponent's card effects
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.indoval)
	c:RegisterEffect(e2)
	--Cannot attack directly
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	c:RegisterEffect(e3)
	--Gains 1000 ATK and DEF for each Dragon monster on the field and/or in either player's GY
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetRange(LOCATION_MZONE)
	e4:SetValue(s.atkval)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e5)
	--Quick Effect: banish this card from the field; negate activation and destroy, then Special Summon during your End Phase
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e6:SetCode(EVENT_CHAINING)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCondition(s.negcon)
	e6:SetCost(s.negcost)
	e6:SetTarget(s.negtg)
	e6:SetOperation(s.negop)
	c:RegisterEffect(e6)
end
s.material_setcode={BUSTER_BLADER_SET,BLUE_EYES_SET}
s.listed_names={CARD_BB_DESTROYER,CARD_BEWD}

--Contact Fusion helpers (send from field to GY)
function s.splimit(e,se,sp,st)
	return not e:GetHandler():IsLocation(LOCATION_EXTRA) or (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
function s.contactfil(tp)
	return Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g)
	Duel.SendtoGrave(g,REASON_COST|REASON_MATERIAL)
end

--Fallback Contact Fusion procedure
function s.cfilter(c,code)
	return c:IsCode(code) and c:IsAbleToGraveAsCost()
end
function s.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g1=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil,CARD_BB_DESTROYER)
	local g2=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil,CARD_BEWD)
	return #g1>0 and #g2>0 and Duel.GetLocationCountFromEx(tp,tp,g1+g2,c)>0
end
function s.sprtg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g1=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil,CARD_BB_DESTROYER)
	local g2=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil,CARD_BEWD)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg1=g1:Select(tp,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local sg2=g2:Select(tp,1,1,nil)
	sg1:Merge(sg2)
	if #sg1==2 then
		sg1:KeepAlive()
		e:SetLabelObject(sg1)
		return true
	end
	return false
end
function s.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	Duel.SendtoGrave(g,REASON_COST|REASON_MATERIAL)
	g:DeleteGroup()
end

--Quick Effect: Banish from field; negate activation and destroy, then Special Summon during your End Phase
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
	--Register return during your End Phase
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE|PHASE_END)
	e1:SetCountLimit(1)
	e1:SetLabel(Duel.GetTurnCount())
	e1:SetLabelObject(c)
	e1:SetCondition(s.retcon)
	e1:SetOperation(s.retop)
	e1:SetReset(RESET_PHASE|PHASE_END|RESET_SELF_TURN,1)
	Duel.RegisterEffect(e1,tp)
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

--Return Special Summon during your End Phase
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	return Duel.IsTurnPlayer(tp) and tc and tc:IsLocation(LOCATION_REMOVED)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc and tc:IsLocation(LOCATION_REMOVED) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)
	end
end