--Beetrooper Covert Squad
local s,id=GetID()
local BEETROOPER_SET=SET_BEETROOPER or 0x172
local TOKEN_BEETROOPER=39843748 --Replace with your actual "Beetrooper Token" ID in the .cdb

function s.initial_effect(c)
	--Can be used from hand as Link Material for a "Beetrooper" Link Monster
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EFFECT_EXTRA_MATERIAL)
	e1:SetRange(LOCATION_HAND)
	e1:SetTargetRange(1,0)
	e1:SetCountLimit(1,id)
	e1:SetOperation(s.extracon)
	e1:SetValue(s.extraval)
	c:RegisterEffect(e1)
	--If banished: Special Summon 1 "Beetrooper Token" (Insect/EARTH/Level 3/ATK 1000/DEF 1000)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_REMOVE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.tktg)
	e2:SetOperation(s.tkop)
	c:RegisterEffect(e2)
end
s.listed_series={BEETROOPER_SET}
s.listed_names={TOKEN_BEETROOPER}

--Effect 1: Extra Link Material from hand (shares OPT ID `id` with Effect 2)
local flag=false
function s.extraval(chk,summon_type,e,...)
	if chk==0 then
		local tp,sc=...
		if summon_type~=SUMMON_TYPE_LINK or not sc:IsSetCard(BEETROOPER_SET) or Duel.GetFlagEffect(tp,id)>0 then
			return Group.CreateGroup()
		else
			flag=true
			return Group.FromCards(e:GetHandler())
		end
	elseif chk==2 then
		flag=false
	end
end
function s.extracon(c,e,tp,sg,mg,lc,og,chk)
	if not lc:IsSetCard(BEETROOPER_SET) then return false end
	local ct=mg:FilterCount(Card.IsLocation,nil,LOCATION_MZONE)
	return ct>0 and (sg+mg):FilterCount(Card.IsLocation,nil,LOCATION_HAND)<2
end

--Effect 2: Special Summon 1 "Beetrooper Token"
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_BEETROOPER,BEETROOPER_SET,TYPES_TOKEN,1000,1000,3,RACE_INSECT,ATTRIBUTE_EARTH) end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.tkop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_BEETROOPER,BEETROOPER_SET,TYPES_TOKEN,1000,1000,3,RACE_INSECT,ATTRIBUTE_EARTH) then return end
	local token=Duel.CreateToken(tp,TOKEN_BEETROOPER)
	Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
end