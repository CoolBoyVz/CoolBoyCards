--Reaper of the Skull Servants
local s,id=GetID()
local CARD_SKULL_SERVANT=32274490
local CARD_KING_OF_SKULL_SERVANTS=36021814

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Xyz Summon: 2 Level 1 monsters, OR 1 "King of the Skull Servants" you control while you have 4+ "Skull Servant" in GY
	if Xyz and Xyz.AddProcedure then
		Xyz.AddProcedure(c,nil,1,2,s.ovfilter,aux.Stringid(id,0),2,s.xyzop)
	else
		aux.AddXyzProcedure(c,nil,1,2,s.ovfilter,aux.Stringid(id,0),2,s.xyzop)
	end
	--Name becomes "Skull Servant" while in the GY
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetValue(CARD_SKULL_SERVANT)
	c:RegisterEffect(e1)
	--Gains 500 ATK and DEF per "Skull Servant" in your GY
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_SET_BASE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_SET_BASE_DEFENSE)
	c:RegisterEffect(e3)
	--While this card has materials, Level 4 or lower Zombie monsters cannot be destroyed by opponent's Spell/Trap effects
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(LOCATION_MZONE,0)
	e4:SetCondition(s.indcon)
	e4:SetTarget(s.indtg)
	e4:SetValue(s.indval)
	c:RegisterEffect(e4)
	--Detach 1 material: Target 1 Level 4 or lower Zombie monster in GY or banished; Special Summon it
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,id)
	e5:SetCost(s.spcost)
	e5:SetTarget(s.sptg)
	e5:SetOperation(s.spop)
	c:RegisterEffect(e5)
	--If destroyed and sent to the GY: Target 1 "King of the Skull Servants" in GY or banished; Special Summon it
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e6:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e6:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
	e6:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e6:SetCode(EVENT_TO_GRAVE)
	e6:SetCountLimit(1,{id,1})
	e6:SetCondition(s.kspcon)
	e6:SetTarget(s.ksptg)
	e6:SetOperation(s.kspop)
	c:RegisterEffect(e6)
end
s.listed_names={CARD_SKULL_SERVANT,CARD_KING_OF_SKULL_SERVANTS}

--Alternative Xyz Summon using "King of the Skull Servants" while you have 4+ "Skull Servant" in GY
function s.ovfilter(c,tp,xyzc)
	return c:IsFaceup() and c:IsSummonCode(xyzc,SUMMON_TYPE_XYZ,tp,CARD_KING_OF_SKULL_SERVANTS)
		and Duel.GetMatchingGroupCount(Card.IsCode,tp,LOCATION_GRAVE,0,nil,CARD_SKULL_SERVANT)>=4
end
function s.xyzop(e,tp,chk)
	if chk==0 then return true end
	return true
end

--ATK/DEF = 500 * number of "Skull Servant" in your GY
function s.atkval(e,c)
	return Duel.GetMatchingGroupCount(Card.IsCode,c:GetControler(),LOCATION_GRAVE,0,nil,CARD_SKULL_SERVANT)*500
end

--Protection while this card has Xyz materials
function s.indcon(e)
	return e:GetHandler():GetOverlayCount()>0
end
function s.indtg(e,c)
	return c:IsRace(RACE_ZOMBIE) and c:IsLevelBelow(4)
end
function s.indval(e,re,rp)
	return rp==1-e:GetHandlerPlayer() and re:IsActiveType(TYPE_SPELL|TYPE_TRAP)
end

--Effect 5: Detach 1, Special Summon 1 Level 4 or lower Zombie from GY or banishment
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_ZOMBIE) and c:IsLevelBelow(4)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp)
		and (chkc:IsLocation(LOCATION_GRAVE) or chkc:IsLocation(LOCATION_REMOVED))
		and s.spfilter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end

--Effect 6: Destroyed and sent to GY -> Special Summon 1 "King of the Skull Servants" from GY or banishment
function s.kspcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_DESTROY)
end
function s.kspfilter(c,e,tp)
	return c:IsCode(CARD_KING_OF_SKULL_SERVANTS)
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.ksptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp)
		and (chkc:IsLocation(LOCATION_GRAVE) or chkc:IsLocation(LOCATION_REMOVED))
		and s.kspfilter(chkc,e,tp) end
	if chk==0 then return true end
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.kspfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectTarget(tp,s.kspfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	end
end
function s.kspop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end