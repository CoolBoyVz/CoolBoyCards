--Ragnaraika Vice Cicada
local s,id=GetID()
local RAGNARAIKA_SET=SET_RAGNARAIKA or 0x1ab

function s.initial_effect(c)
	--Link Summon: 1 Level 4 or lower Insect, Plant, or Reptile monster
	c:EnableReviveLimit()
	if Link and Link.AddProcedure then
		Link.AddProcedure(c,s.matfilter,1,1)
	else
		aux.AddLinkProcedure(c,s.matfilter,1,1)
	end
	--You can only Link Summon "Ragnaraika Vice Cicada" once per turn
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)
	local e0b=Effect.CreateEffect(c)
	e0b:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
	e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0b:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0b:SetCondition(s.regcon)
	e0b:SetOperation(s.regop)
	c:RegisterEffect(e0b)
	--Effect 1: Banish up to 2 Insect/Plant/Reptile from GY; add that many "Ragnaraika" monsters with different names from Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	--Effect 2 (GY): Target 1 Insect/Plant/Reptile you control; place it on bottom of Deck, and if you do, Special Summon this card
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--Track non-Insect/Plant/Reptile Special Summons each turn for the activation restriction
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
s.listed_series={RAGNARAIKA_SET}

function s.matfilter(c,lc,sumtype,tp)
	return c:IsLevelBelow(4) and c:IsRace(RACE_INSECT|RACE_PLANT|RACE_REPTILE,lc,sumtype,tp)
end

--Can only Link Summon "Ragnaraika Vice Cicada" once per turn
function s.splimit(e,se,sp,st)
	if (st&SUMMON_TYPE_LINK)==SUMMON_TYPE_LINK then
		return Duel.GetFlagEffect(sp,id)==0
	end
	return true
end
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return