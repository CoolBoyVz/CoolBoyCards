--Legendary Six Samurai - Ieyasu
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d

function s.initial_effect(c)
	--Effect 1: To Tribute Summon this card face-up, you can Tribute Continuous Spell/Trap Card(s)
	--you control, as well as monsters.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(s.otcon)
	e1:SetTarget(s.ottg)
	e1:SetOperation(s.otop)
	e1:SetValue(SUMMON_TYPE_TRIBUTE)
	c:RegisterEffect(e1)
	--Effect 2: Unaffected by the effects of cards with the same card type (Monster, Spell, and/or Trap)
	--as the original card type of the cards Tributed for its Tribute Summon.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetValue(s.valcheck)
	c:RegisterEffect(e2)
	local e2b=Effect.CreateEffect(c)
	e2b:SetType(EFFECT_TYPE_SINGLE)
	e2b:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2b:SetCode(EFFECT_IMMUNE_EFFECT)
	e2b:SetRange(LOCATION_MZONE)
	e2b:SetCondition(s.immcon)
	e2b:SetValue(s.efilter)
	e2b:SetLabelObject(e2)
	c:RegisterEffect(e2b)
	--Effect 3: Once per turn, during either player's turn, if you control this Tribute Summoned monster:
	--Your opponent can only activate 1 Spell/Trap that turn.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_DRAW_PHASE|TIMING_STANDBY_PHASE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.limcon)
	e3:SetOperation(s.limop)
	c:RegisterEffect(e3)
	--Effect 4: If this card would be destroyed, you can destroy another face-up "Six Samurai" monster you control instead.
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(EFFECT_DESTROY_REPLACE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTarget(s.desreptg)
	e4:SetOperation(s.desrepop)
	c:RegisterEffect(e4)
	--Track opponent's Spell/Trap activations per turn for Effect 3
	aux.GlobalCheck(s,function()
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(s.checkop)
		Duel.RegisterEffect(ge1,0)
	end)
end
s.listed_series={SET_SIX_SAMURAI}

function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	if re:IsActiveType(TYPE_SPELL|TYPE_TRAP) then
		Duel.RegisterFlagEffect(rp,id+100,RESET_PHASE|PHASE_END,0,1)
	end
end

--Effect 1: Tribute Summon using Continuous Spell/Trap(s) as well as monsters
function s.otfilter(c)
	return c:IsType(TYPE_CONTINUOUS) and c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsFaceup() and c:IsReleasable()
end
function s.otcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(s.otfilter,tp,LOCATION_SZONE,0,nil)
	local mg=Duel.GetTributeGroup(c)
	mg:Merge(g)
	return minc<=2 and #mg>=2 and Duel.GetMZoneCount(tp,mg)>0
end
function s.ottg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Duel.GetMatchingGroup(s.otfilter,tp,LOCATION_SZONE,0,nil)
	local mg=Duel.GetTributeGroup(c)
	mg:Merge(g)
	local sg=aux.SelectUnselectGroup(mg,e,tp,2,2,aux.ChkfMMZ(1),1,tp,HINTMSG_RELEASE,nil,nil,true)
	if #sg==2 then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.otop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	c:SetMaterial(g)
	Duel.Release(g,REASON_SUMMON|REASON_MATERIAL)
	g:DeleteGroup()
end

--Effect 2: Track original card types of Tributed materials
function s.valcheck(e,c)
	local g=c:GetMaterial()
	local tpe=0
	for tc in aux.Next(g) do
		local ot=tc:GetOriginalType()
		if (ot&TYPE_MONSTER)~=0 then tpe=tpe|TYPE_MONSTER end
		if (ot&TYPE_SPELL)~=0 then tpe=tpe|TYPE_SPELL end
		if (ot&TYPE_TRAP)~=0 then tpe=tpe|TYPE_TRAP end
	end
	e:SetLabel(tpe)
end
function s.immcon(e)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_TRIBUTE)
end
function s.efilter(e,re)
	local tpe=e:GetLabelObject():GetLabel()
	return re:IsActiveType(tpe) and re:GetOwner()~=e:GetHandler()
end

--Effect 3: Opponent can only activate 1 Spell/Trap that turn
function s.limcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_TRIBUTE)
end
function s.limop(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(0,1)
	e1:SetValue(s.aclimit)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.aclimit(e,re,tp)
	return re:IsActiveType(TYPE_SPELL|TYPE_TRAP) and Duel.GetFlagEffect(tp,id+100)>=1
end

--Effect 4: Destroy another face-up "Six Samurai" monster you control instead
function s.repfilter(c,e)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI) and c:IsType(TYPE_MONSTER)
		and not c:IsStatus(STATUS_DESTROY_CONFIRMED|STATUS_BATTLE_DESTROYED)
		and c:IsDestructable(e)
end
function s.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:IsReason(REASON_REPLACE)
		and Duel.IsExistingMatchingCard(s.repfilter,tp,LOCATION_MZONE,0,1,c,e) end
	if Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,2)) then --str3 in .cdb
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
		local g=Duel.SelectMatchingCard(tp,s.repfilter,tp,LOCATION_MZONE,0,1,1,c,e)
		e:SetLabelObject(g:GetFirst())
		g:GetFirst():SetStatus(STATUS_DESTROY_CONFIRMED,true)
		return true
	end
	return false
end
function s.desrepop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	tc:SetStatus(STATUS_DESTROY_CONFIRMED,false)
	Duel.Destroy(tc,REASON_EFFECT|REASON_REPLACE)
end