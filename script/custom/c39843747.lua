--Beetrooper Covert Squad
local s,id=GetID()
local BEETROOPER_SET=SET_BEETROOPER or 0x172
local TOKEN_BEETROOPER=39843748 --Change this if you use a different Token ID in your .cdb

function s.initial_effect(c)
	--Can be used as Link Material from the hand for a "Beetrooper" Link Monster
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_MATERIAL)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetTargetRange(1,0)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_DUEL)
	e1:SetOperation(s.extracon)
	e1:SetValue(s.extraval)
	c:RegisterEffect(e1)
	--When used as Fusion Material for an Insect monster, can also use 1 "Beetrooper" monster from Deck
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_EXTRA_FUSION_MATERIAL)
	e2:SetRange(LOCATION_DECK)
	e2:SetTargetRange(LOCATION_DECK,0)
	e2:SetCountLimit(1,{id,1},EFFECT_COUNT_CODE_DUEL)
	e2:SetCondition(s.fcon)
	e2:SetTarget(s.ftg)
	e2:SetOperation(s.fop)
	e2:SetValue(s.fval)
	c:RegisterEffect(e2)
	--If banished: Special Summon 1 "Beetrooper Token" (Insect/EARTH/Level 3/ATK 1000/DEF 1000)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
	e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_REMOVE)
	e3:SetCountLimit(1,{id,2},EFFECT_COUNT_CODE_DUEL)
	e3:SetTarget(s.tktg)
	e3:SetOperation(s.tkop)
	c:RegisterEffect(e3)
end
s.listed_series={BEETROOPER_SET}

--Effect 1: Hand Link Material for a "Beetrooper" Link Monster
function s.extracon(c,e,tp,sg,mg,lc,og,chk)
	return (sg+mg):Filter(Card.IsLocation,nil,LOCATION_HAND):IsExists(Card.IsCode,1,nil,id)
end
function s.extraval(chk,summon_type,e,...)
	if chk==0 then
		local tp,sc=...
		if summon_type~=SUMMON_TYPE_LINK or not sc:IsSetCard(BEETROOPER_SET) then
			return Group.CreateGroup()
		else
			return Group.FromCards(e:GetHandler())
		end
	end
end

--Effect 2: Deck Fusion Material when Fusion Summoning an Insect monster using this card
function s.fcon(e)
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),id+1)==0
end
function s.ftg(e,c)
	return c:IsSetCard(BEETROOPER_SET) and c:IsType(TYPE_MONSTER)
end
function s.fop(e,tp,eg,ep,ev,re,r,rp)
	Duel.RegisterFlagEffect(tp,id+1,0,0,1)
end
function s.fval(e,c)
	if not c then return false end
	return c:IsRace(RACE_INSECT) and c:IsType(TYPE_FUSION)
end

--Effect 3: Special Summon 1 "Beetrooper Token" when banished
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_BEETROOPER,BEETROOPER_SET,TYPES_TOKEN,1000,1000,3,RACE_INSECT,ATTRIBUTE_EARTH) end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.tkop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_BEETROOPER,BEETROOPER_SET,TYPES_TOKEN,1000,1000,3,RACE_INSECT,ATTRIBUTE_EARTH) then return end
	local token=Duel.CreateToken(tp,TOKEN_BEETROOPER)
	Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
end