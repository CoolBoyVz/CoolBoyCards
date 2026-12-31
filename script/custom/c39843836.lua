--Chimera the Phantom Beast of Nightmares
local s,id=GetID()
local CARD_CHIMERA_FLYING_MYTHICAL_BEAST=04796100
local CARD_CHIMERA_FUSION=63136489

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Materials: 1 Illusion monster + 1 Beast, Fiend, or Illusion Fusion Monster
	Fusion.AddProcMix(c,true,true,
		aux.FilterBoolFunctionEx(Card.IsRace,RACE_ILLUSION),
		s.matfilter)
	--Must first be Fusion Summoned, or Special Summoned by its own procedure
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	--Alternate Summon: From Extra Deck or GY by shuffling 1 banished "Chimera Fusion" and using monsters you control as Fusion Material
	local e_proc=Effect.CreateEffect(c)
	e_proc:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e_proc:SetType(EFFECT_TYPE_FIELD)
	e_proc:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e_proc:SetCode(EFFECT_SPSUMMON_PROC)
	e_proc:SetRange(LOCATION_EXTRA|LOCATION_GRAVE)
	e_proc:SetValue(SUMMON_TYPE_FUSION)
	e_proc:SetCondition(s.altcon)
	e_proc:SetTarget(s.alttg)
	e_proc:SetOperation(s.altop)
	c:RegisterEffect(e_proc)
	--Effect 1: If this card battles a monster, neither can be destroyed by that battle
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(s.indtg)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	--Effect 2: Name becomes "Chimera the Flying Mythical Beast" while on the field or in the GY
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_CHANGE_CODE)
	e2:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
	e2:SetValue(CARD_CHIMERA_FLYING_MYTHICAL_BEAST)
	c:RegisterEffect(e2)
	--Effect 3: Once per chain (Quick Effect): Banish 1 Beast, Fiend, or Illusion monster from your GY;
	--activate 1 of these effects. (You can only banish each Type once per turn.)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetCategory(CATEGORY_DISABLE|CATEGORY_ATKCHANGE|CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END|TIMING_END_PHASE)
	e3:SetCountLimit(1,0,EFFECT_COUNT_CODE_CHAIN)
	e3:SetCost(s.effcost)
	e3:SetTarget(s.efftg)
	e3:SetOperation(s.effop)
	c:RegisterEffect(e3)
end
s.listed_names={CARD_CHIMERA_FLYING_MYTHICAL_BEAST,CARD_CHIMERA_FUSION}

--Material 2: Fusion Monster that is Beast, Fiend, or Illusion
function s.matfilter(c,fc,sumtype,tp)
	return c:IsType(TYPE_FUSION,fc,sumtype,tp) and c:IsRace(RACE_BEAST|RACE_FIEND|RACE_ILLUSION,fc,sumtype,tp)
end

--Alternate Summon procedure helpers
function s.cffilter(c)
	return c:IsFaceup() and c:IsCode(CARD_CHIMERA_FUSION) and c:IsAbleToDeckOrExtraAsCost()
end
function s.altmatfilter(c,fc,tp)
	return c:IsFaceup() and c:IsCanBeFusionMaterial(fc) and c:IsAbleToGraveAsCost()
		and (c:IsRace(RACE_ILLUSION) or (c:IsType(TYPE_FUSION) and c:IsRace(RACE_BEAST|RACE_FIEND|RACE_ILLUSION)))
end
function s.altrescon(sg,e,tp,mg)
	local c=e:GetHandler()
	local ok_zone=(c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,sg,c)>0)
		or (c:IsLocation(LOCATION_GRAVE) and Duel.GetMZoneCount(tp,sg)>0)
	if not ok_zone or #sg~=2 then return false end
	return sg:IsExists(function(tc)
		return tc:IsRace(RACE_ILLUSION) and sg:IsExists(function(oc)
			return oc~=tc and oc:IsType(TYPE_FUSION) and oc:IsRace(RACE_BEAST|RACE_FIEND|RACE_ILLUSION)
		end,1,nil)
	end,1,nil)
end
function s.altcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	if not Duel.IsExistingMatchingCard(s.cffilter,tp,LOCATION_REMOVED,0,1,nil) then return false end
	local mg=Duel.GetMatchingGroup(s.altmatfilter,tp,LOCATION_MZONE,0,c,c,tp)
	return aux.SelectUnselectGroup(mg,e,tp,2,2,s.altrescon,0)
end
function s.alttg(e,tp,eg,ep,ev,re,r,rp,c)
	local mg=Duel.GetMatchingGroup(s.altmatfilter,tp,LOCATION_MZONE,0,c,c,tp)
	local sg=aux.SelectUnselectGroup(mg,e,tp,2,2,s.altrescon,1,tp,HINTMSG_FMATERIAL,nil,nil,true)
	if #sg==2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
		local cf=Duel.SelectMatchingCard(tp,s.cffilter,tp,LOCATION_REMOVED,0,1,1,nil):GetFirst()
		if cf then
			sg:KeepAlive()
			e:SetLabelObject({sg,cf})
			return true
		end
	end
	return false
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
	local obj=e:GetLabelObject()
	local sg=obj[1]
	local cf=obj[2]
	if cf then
		Duel.SendtoDeck(cf,nil,SEQ_DECKSHUFFLE,REASON_COST)
	end
	if sg then
		c:SetMaterial(sg)
		Duel.SendtoGrave(sg,REASON_COST|REASON_MATERIAL|REASON_FUSION)
		sg:DeleteGroup()
	end
end

--Effect 1: Neither monster can be destroyed by battle
function s.indtg(e,c)
	local h=e:GetHandler()
	return c==h or c==h:GetBattleTarget()
end

--Effect 3: Banish 1 Beast, Fiend, or Illusion from GY (each Type once per turn)
function s.gycostfilter(c,tp)
	if not (c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()) then return false end
	local b_beast=c:IsRace(RACE_BEAST) and Duel.GetFlagEffect(tp,id+1)==0
	local b_fiend=c:IsRace(RACE_FIEND) and Duel.GetFlagEffect(tp,id+2)==0
	local b_illusion=c:IsRace(RACE_ILLUSION) and Duel.GetFlagEffect(tp,id+3)==0
	return b_beast or b_fiend or b_illusion
end
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.gycostfilter,tp,LOCATION_GRAVE,0,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local tc=Duel.SelectMatchingCard(tp,s.gycostfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
	if tc then
		if tc:IsRace(RACE_BEAST) then
			Duel.RegisterFlagEffect(tp,id+1,RESET_PHASE|PHASE_END,0,1)
		elseif tc:IsRace(RACE_FIEND) then
			Duel.RegisterFlagEffect(tp,id+2,RESET_PHASE|PHASE_END,0,1)
		elseif tc:IsRace(RACE_ILLUSION) then
			Duel.RegisterFlagEffect(tp,id+3,RESET_PHASE|PHASE_END,0,1)
		end
		Duel.Remove(tc,POS_FACEUP,REASON_COST)
	end
end
function s.disfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL|TYPE_TRAP) and not c:IsDisabled()
end
function s.atkfilter(c)
	return c:IsFaceup() and c:GetAttack()>0
end
function s.thfilter(c)
	return c:IsRace(RACE_ILLUSION) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.atkfilter,tp,0,LOCATION_MZONE,1,nil)
	local b3=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil)
	if chk==0 then return b1 or b2 or b3 end
	local ops={}
	local opval={}
	if b1 then
		table.insert(ops,aux.Stringid(id,2)) --str3
		table.insert(opval,1)
	end
	if b2 then
		table.insert(ops,aux.Stringid(id,3)) --str4
		table.insert(opval,2)
	end
	if b3 then
		table.insert(ops,aux.Stringid(id,4)) --str5
		table.insert(opval,3)
	end
	local op=opval[Duel.SelectOption(tp,table.unpack(ops))+1]
	e:SetLabel(op)
	if op==1 then
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,1,0,LOCATION_ONFIELD)
	elseif op==2 then
		Duel.SetOperationInfo(0,CATEGORY_ATKCHANGE,nil,1,1-tp,LOCATION_MZONE)
	elseif op==3 then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
	end
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	if op==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
		local tc=Duel.SelectMatchingCard(tp,s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil):GetFirst()
		if tc then
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT|RESETS_STANDARD)
			tc:RegisterEffect(e2)
		end
	elseif op==2 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local tc=Duel.SelectMatchingCard(tp,s.atkfilter,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
		if tc then
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetValue(0)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	elseif op==3 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	end
end