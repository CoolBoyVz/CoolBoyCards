--Buster Blader, the Dragon Protector Swordsman
local s,id=GetID()
local CARD_BUSTER_BLADER=78193831
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7
local DESTRUCTION_SWORD_SET=SET_DESTRUCTION_SWORD or 0xd6

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Summon: 1 "Buster Blader" + 1+ monsters Special Summoned from the Extra Deck
	if Fusion and Fusion.AddProcMixRep then
		Fusion.AddProcMixRep(c,true,true,s.matfilter,1,99,CARD_BUSTER_BLADER)
	elseif aux.AddFusionProcMixRep then
		aux.AddFusionProcMixRep(c,true,true,s.matfilter,1,99,CARD_BUSTER_BLADER)
	end
	--Must be Fusion Summoned
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	--Cannot attack directly
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	c:RegisterEffect(e1)
	--Gains 500 ATK/DEF for each "Destruction Sword" monster on your field and in your GY
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	--Piercing battle damage
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_PIERCE)
	c:RegisterEffect(e4)
	--Quick Effect: When opponent activates a Spell/Trap Card or monster effect while they control a Dragon monster; negate and destroy
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,0))
	e5:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e5:SetCode(EVENT_CHAINING)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,id)
	e5:SetCondition(s.negcon)
	e5:SetTarget(s.negtg)
	e5:SetOperation(s.negop)
	c:RegisterEffect(e5)
end
s.material_setcode={BUSTER_BLADER_SET}
s.listed_series={BUSTER_BLADER_SET,DESTRUCTION_SWORD_SET}
s.listed_names={CARD_BUSTER_BLADER}

--Fusion Material filter: monsters Special Summoned from the Extra Deck
function s.matfilter(c,fc,sumtype,tp)
	return c:IsSummonLocation(LOCATION_EXTRA)
end

--ATK/DEF boost: 500 for each "Destruction Sword" monster on your field and in your GY
function s.dsfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE))
		and c:IsSetCard(DESTRUCTION_SWORD_SET) and c:IsType(TYPE_MONSTER)
end
function s.atkval(e,c)
	return Duel.GetMatchingGroupCount(s.dsfilter,e:GetHandlerPlayer(),LOCATION_MZONE|LOCATION_GRAVE,0,nil)*500
end

--Effect 5: Opponent activates a Spell/Trap Card or monster effect while controlling a Dragon monster
function s.drgfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
		and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE))
		and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		and Duel.IsExistingMatchingCard(s.drgfilter,tp,0,LOCATION_MZONE,1,nil)
		and Duel.IsChainNegatable(ev)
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