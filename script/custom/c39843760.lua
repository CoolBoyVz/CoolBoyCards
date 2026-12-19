--Buster Blader, Magical Destruction Swordsman
local s,id=GetID()
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7
local DESTRUCTION_SWORD_SET=SET_DESTRUCTION_SWORD or 0xd6
local CARD_BUSTER_BLADER=78193831

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Summon: "Buster Blader" + 1 Spellcaster monster
	if Fusion and Fusion.AddProcMix then
		Fusion.AddProcMix(c,true,true,CARD_BUSTER_BLADER,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER))
	elseif aux.AddFusionProcMix then
		aux.AddFusionProcMix(c,true,true,CARD_BUSTER_BLADER,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER))
	end
	--Must first be either Fusion Summoned, or Special Summoned from your Extra Deck by Tributing 1 "Buster Blader" monster equipped with a Spellcaster monster
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	local e0b=Effect.CreateEffect(c)
	e0b:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e0b:SetType(EFFECT_TYPE_FIELD)
	e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0b:SetCode(EFFECT_SPSUMMON_PROC)
	e0b:SetRange(LOCATION_EXTRA)
	e0b:SetCondition(s.sprcon)
	e0b:SetTarget(s.sprtg)
	e0b:SetOperation(s.sprop)
	c:RegisterEffect(e0b)
	--If Summoned this way (Fusion or alt procedure): Set 1 "Destruction Sword" S/T from Deck, GY, or banished (can be activated this turn)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.setcon)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	--When a Spell/Trap Card or Effect is activated (Quick Effect): discard 1 card; negate that effect, then optionally banish 1 card on the field
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e2:SetCategory(CATEGORY_DISABLE|CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)
	--Gains 500 ATK for each Dragon monster on the field and in the GY
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(s.atkval)
	c:RegisterEffect(e3)
end
s.material_setcode={BUSTER_BLADER_SET}
s.listed_series={BUSTER_BLADER_SET,DESTRUCTION_SWORD_SET}
s.listed_names={CARD_BUSTER_BLADER}

--Alternate Special Summon procedure: Tribute 1 "Buster Blader" monster equipped with a Spellcaster monster
function s.eqspellfilter(c)
	return (c:IsOriginalRace(RACE_SPELLCASTER) or c:IsRace(RACE_SPELLCASTER))
end
function s.tribfilter(c,tp,sc)
	return c:IsFaceup() and c:IsSetCard(BUSTER_BLADER_SET) and c:IsType(TYPE_MONSTER)
		and c:IsReleasable()
		and c:GetEquipGroup():IsExists(s.eqspellfilter,1,nil)
		and Duel.GetLocationCountFromEx(tp,tp,c,sc)>0
end
function s.sprcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.IsExistingMatchingCard(s.tribfilter,tp,LOCATION_MZONE,0,1,nil,tp,c)
end
function s.sprtg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Duel.GetMatchingGroup(s.tribfilter,tp,LOCATION_MZONE,0,nil,tp,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	end
	return false
end
function s.sprop(e,tp,eg,ep,ev,re,r,rp,c)
	local tc=e:GetLabelObject()
	if not tc then return end
	Duel.Release(tc,REASON_COST|REASON_MATERIAL)
end

--Effect 1: Set 1 "Destruction Sword" S/T from Deck, GY, or banished (can be activated this turn)
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) or c:IsSummonLocation(LOCATION_EXTRA)
end
function s.setfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_DECK|LOCATION_GRAVE))
		and c:IsSetCard(DESTRUCTION_SWORD_SET) and c:IsType(TYPE_SPELL|TYPE_TRAP)
		and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK|LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK|LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	if tc and Duel.SSet(tp,tc)>0 then
		--Can be activated this turn
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		tc:RegisterEffect(e2)
	end
end

--Effect 2: Quick Effect negate Spell/Trap card or effect, then optionally banish 1 card on the field
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsActiveType(TYPE_SPELL|TYPE_TRAP) and Duel.IsChainDisablable(ev)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST|REASON_DISCARD)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	Duel.SetPossibleOperationInfo(0,CATEGORY_REMOVE,nil,1,PLAYER_ALL,LOCATION_ONFIELD)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateEffect(ev) then
		local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
		if #rg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
			local sg=rg:Select(tp,1,1,nil)
			Duel.HintSelection(sg)
			Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
		end
	end
end

--Effect 3: Gains 500 ATK for each Dragon monster on the field and in the GY
function s.drgfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsRace(RACE_DRAGON)
end
function s.atkval(e,c)
	return Duel.GetMatchingGroupCount(s.drgfilter,e:GetHandlerPlayer(),LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,nil)*500
end