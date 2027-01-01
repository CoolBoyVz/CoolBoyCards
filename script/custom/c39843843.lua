--Orcustrated Concerto
local s,id=GetID()
local SET_ORCUST=0x11b
local SET_WORLD_LEGACY=0xfe
local TOKEN_WORLD_LEGACY=46647145 --Official World Legacy Token

function s.initial_effect(c)
	--You cannot activate this card if you activated a non-DARK monster effect.
	--Special Summon 1 "World Legacy Token" (Machine/DARK/Level 1/ATK 0/DEF 0),
	--and if you do, destroy 1 "Orcust" or "World Legacy" monster in your hand, field, or Extra Deck,
	--then, if you destroyed a card from your hand and it was sent to the GY by this effect,
	--you can Special Summon 1 more "World Legacy Token".
	--After this effect resolves, you cannot Special Summon for the rest of the turn, except DARK monsters.
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN|CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--Track non-DARK monster effect activations this turn
	Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,s.chainfilter)
end
s.listed_series={SET_ORCUST,SET_WORLD_LEGACY}

--Return false if the activated effect is from a non-DARK monster
function s.chainfilter(re,tp,cid)
	return not (re:IsActiveType(TYPE_MONSTER) and not re:GetHandler():IsAttribute(ATTRIBUTE_DARK))
end

--Cannot activate if you activated a non-DARK monster effect this turn
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_CHAIN)==0 end
end

--Filter: "Orcust" or "World Legacy" monster in hand, field, or Extra Deck
function s.desfilter(c)
	return (c:IsSetCard(SET_ORCUST) or c:IsSetCard(SET_WORLD_LEGACY))
		and c:IsType(TYPE_MONSTER) and (not c:IsOnField() or c:IsFaceup())
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_WORLD_LEGACY,SET_WORLD_LEGACY,TYPES_TOKEN,0,0,1,RACE_MACHINE,ATTRIBUTE_DARK)
			and Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_EXTRA,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_EXTRA)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_WORLD_LEGACY,SET_WORLD_LEGACY,TYPES_TOKEN,0,0,1,RACE_MACHINE,ATTRIBUTE_DARK) then
		local token=Duel.CreateToken(tp,TOKEN_WORLD_LEGACY)
		if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local tc=Duel.SelectMatchingCard(tp,s.desfilter,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_EXTRA,0,1,1,nil):GetFirst()
			if tc then
				local from_hand=tc:IsLocation(LOCATION_HAND)
				if Duel.Destroy(tc,REASON_EFFECT)>0 and from_hand and tc:IsLocation(LOCATION_GRAVE)
					and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
					and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN_WORLD_LEGACY,SET_WORLD_LEGACY,TYPES_TOKEN,0,0,1,RACE_MACHINE,ATTRIBUTE_DARK)
					and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then --str1 in .cdb
					Duel.BreakEffect()
					local token2=Duel.CreateToken(tp,TOKEN_WORLD_LEGACY)
					Duel.SpecialSummon(token2,0,tp,tp,false,false,POS_FACEUP)
				end
			end
		end
	end
	--Rest of the turn DARK lock
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
end

function s.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_DARK)
end