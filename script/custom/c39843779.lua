--Necromancer of the Skull Servants
local s,id=GetID()
local CARD_SKULL_SERVANT=32274490

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Standard Synchro Summon: 1 Tuner + 1+ non-Tuner monsters
	if Synchro and Synchro.AddProcedure then
		Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
	else
		aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	end
	--Alternative Synchro Summon: 1 "Wight" or "Skull Servant" monster (treated as a Level 3 Tuner) + 1 Level 1 non-Tuner monster
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_IGNORE_IMMUNE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetValue(SUMMON_TYPE_SYNCHRO)
	e0:SetCondition(s.altcon)
	e0:SetTarget(s.alttg)
	e0:SetOperation(s.altop)
	c:RegisterEffect(e0)
	--Material check: count "Wight" or "Skull Servant" monsters used for Synchro Summon
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_MATERIAL_CHECK)
	e1:SetValue(s.valcheck)
	c:RegisterEffect(e1)
	--Gains 1000 ATK for each "Wight" or "Skull Servant" monster used as Synchro Material
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.atkcon)
	e2:SetOperation(s.atkop)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	--When your opponent activates a Spell/Trap Card: negate the activation and destroy it (up to # of "Wight"/"Skull Servant" materials used per turn)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e3:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.negcon)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
end
s.listed_names={CARD_SKULL_SERVANT}

--Check if a monster is "Skull Servant" or a "Wight" monster
function s.is_wight_or_ss(c)
	return c:IsCode(CARD_SKULL_SERVANT) or (c.ListsCode and c:ListsCode(CARD_SKULL_SERVANT))
end

--Alternative Synchro Summon helpers: 1 "Wight"/"Skull Servant" (as Level 3 Tuner) + 1 Level 1 non-Tuner
function s.alt_tuner_filter(c,sc)
	return c:IsFaceup() and s.is_wight_or_ss(c) and c:IsCanBeSynchroMaterial(sc)
end
function s.alt_nontuner_filter(c,sc)
	return c:IsFaceup() and c:IsLevel(1) and c:IsCanBeSynchroMaterial(sc)
end
function s.alt_rescon(sg,e,tp,mg)
	if #sg~=2 then return false end
	local c1,c2=sg:GetFirst(),sg:GetNext()
	local sc=e:GetHandler()
	return Duel.GetLocationCountFromEx(tp,tp,sg,sc)>0
		and ((s.alt_tuner_filter(c1,sc) and s.alt_nontuner_filter(c2,sc))
		or (s.alt_tuner_filter(c2,sc) and s.alt_nontuner_filter(c1,sc)))
end
function s.altcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(function(tc) return s.alt_tuner_filter(tc,c) or s.alt_nontuner_filter(tc,c) end,tp,LOCATION_MZONE,0,nil)
	return aux.SelectUnselectGroup(g,e,tp,2,2,s.alt_rescon,0)
end
function s.alttg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Duel.GetMatchingGroup(function(tc) return s.alt_tuner_filter(tc,c) or s.alt_nontuner_filter(tc,c) end,tp,LOCATION_MZONE,0,nil)
	local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.alt_rescon,1,tp,HINTMSG_SMATERIAL,nil,nil,true)
	if #sg==2 then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	c:SetMaterial(g)
	Duel.SendtoGrave(g,REASON_MATERIAL|REASON_SYNCHRO)
	g:DeleteGroup()
end

--Count "Wight" / "Skull Servant" monsters used as Synchro Material
function s.valcheck(e,c)
	local ct=c:GetMaterial():FilterCount(s.is_wight_or_ss,nil)
	e:SetLabel(ct)
end

--Apply ATK boost and store negate limit when Synchro Summoned
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabelObject():GetLabel()
	if ct>0 then
		c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,ct)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(ct*1000)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
		c:RegisterEffect(e1)
	end
end

--Quick Effect: negate opponent's Spell/Trap Card activation up to ct times per turn
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local max_ct=c:GetFlagEffectLabel(id) or 0
	return not c:IsStatus(STATUS_BATTLE_DESTROYED)
		and rp==1-tp
		and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and re:IsActiveType(TYPE_SPELL|TYPE_TRAP)
		and Duel.IsChainNegatable(ev)
		and max_ct>0
		and c:GetFlagEffect(id+1)<max_ct
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:GetHandler():RegisterFlagEffect(id+1,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) and re:GetHandler():IsDestructable() then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		Duel.Destroy(eg,REASON_EFFECT)
	end
end