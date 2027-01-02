--Traptrix Photouris
local s,id=GetID()
local SET_TRAPTRIX=0x108a
local SET_HOLE=0x4c

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Xyz Summon: 3 Level 4 monsters
	Xyz.AddProcedure(c,nil,4,3)
	--Once per turn, you can also Xyz Summon "Traptrix Photouris" by using 1 "Traptrix" Plant monster you control
	--and 1 Spell/Set Trap on the field as material.
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e0:SetCondition(s.xyzcon)
	e0:SetTarget(s.xyztg)
	e0:SetOperation(s.xyzop)
	e0:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e0)
	--Unaffected by Trap effects while it has material.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(function(e) return e:GetHandler():GetOverlayCount()>0 end)
	e1:SetValue(function(_,te) return te:IsActiveType(TYPE_TRAP) end)
	c:RegisterEffect(e1)
	--Gains 700 ATK for each material attached to it.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(function(e) return e:GetHandler():GetOverlayCount()*700 end)
	c:RegisterEffect(e2)
	--Detach up to 3 materials; choose 1 unused Main Monster Zone or S/T Zone for each; those zones cannot be used this turn.
	--Quick Effect if you have a "Hole" Trap as material.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.igncon)
	e3:SetCost(s.discost)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
	local e3q=e3:Clone()
	e3q:SetType(EFFECT_TYPE_QUICK_O)
	e3q:SetCode(EVENT_FREE_CHAIN)
	e3q:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e3q:SetCondition(s.quickcon)
	c:RegisterEffect(e3q)
end
s.listed_series={SET_TRAPTRIX,SET_HOLE}

--Alternate Xyz Summon
function s.mfilter1(c,tp)
	return c:IsFaceup() and c:IsSetCard(SET_TRAPTRIX) and c:IsRace(RACE_PLANT) and c:IsControler(tp)
end
function s.mfilter2(c)
	return c:IsType(TYPE_SPELL) or (c:IsFacedown() and c:IsLocation(LOCATION_SZONE))
end
function s.xyzcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		and Duel.IsExistingMatchingCard(s.mfilter1,tp,LOCATION_MZONE,0,1,nil,tp)
		and Duel.IsExistingMatchingCard(s.mfilter2,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil)
end
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local g1=Duel.SelectMatchingCard(tp,s.mfilter1,tp,LOCATION_MZONE,0,1,1,nil,tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	local g2=Duel.SelectMatchingCard(tp,s.mfilter2,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil)
	g1:Merge(g2)
	if #g1==2 then
		g1:KeepAlive()
		e:SetLabelObject(g1)
		return true
	end
	return false
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	local mg=Group.CreateGroup()
	for tc in aux.Next(g) do
		local og=tc:GetOverlayGroup()
		if #og>0 then mg:Merge(og) end
	end
	if #mg>0 then Duel.Overlay(c,mg) end
	c:SetMaterial(g)
	Duel.Overlay(c,g)
	g:DeleteGroup()
end

--Zone lock
function s.has_hole(c)
	return c:GetOverlayGroup():IsExists(function(oc) return oc:IsType(TYPE_TRAP) and oc:IsSetCard(SET_HOLE) end,1,nil)
end
function s.igncon(e,tp,eg,ep,ev,re,r,rp)
	return not s.has_hole(e:GetHandler())
end
function s.quickcon(e,tp,eg,ep,ev,re,r,rp)
	return s.has_hole(e:GetHandler())
end
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	local ct=c:RemoveOverlayCard(tp,1,3,REASON_COST)
	e:SetLabel(ct)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE,PLAYER_NONE,0)+Duel.GetLocationCount(1-tp,LOCATION_MZONE,PLAYER_NONE,0)
			+Duel.GetLocationCount(tp,LOCATION_SZONE,PLAYER_NONE,0)+Duel.GetLocationCount(1-tp,LOCATION_SZONE,PLAYER_NONE,0)>0
	end
	local ct=e:GetLabel()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLEZONE)
	local zone=Duel.SelectDisableField(tp,ct,LOCATION_MZONE|LOCATION_SZONE,LOCATION_MZONE|LOCATION_SZONE,0x00ff00ff)
	e:SetLabel(zone)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local zone=e:GetLabel()
	if zone==0 then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DISABLE_FIELD)
	e1:SetValue(zone)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end