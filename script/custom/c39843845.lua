--Hidenobi, Shien's Successor
local s,id=GetID()
local SET_SHIEN=0x20
local SET_SIX_SAMURAI=0x3d
local SET_SECRET_SIX_SAMURAI=0x103d

function s.initial_effect(c)
	--Always treated as a "Six Samurai" card (also set 0x3d in DataEditorX)
	--You can only Special Summon "Hidenobi, Shien's Successor" once per turn.
	c:SetSPSummonOnce(id)
	--Effect 1: If a "Six Samurai" monster(s) is moved from your GY or Extra Deck to a different place:
	--You can Special Summon this card from your hand.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_REMOVE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_CHAIN)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_TO_HAND)
	c:RegisterEffect(e1b)
	local e1c=e1:Clone()
	e1c:SetCode(EVENT_TO_DECK)
	c:RegisterEffect(e1c)
	local e1d=e1:Clone()
	e1d:SetCode(EVENT_TO_GRAVE)
	c:RegisterEffect(e1d)
	local e1e=e1:Clone()
	e1e:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1e)
	--Effect 2: If this card is Summoned:
	--You can Special Summon 1 "Secret Six Samurai" monster from your Deck with a different Attribute
	--from the monsters in your GY, but your opponent gains LP equal to that monster's ATK when that
	--Summoned monster leaves the field, also banish this card when it leaves the field.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(s.sp2tg)
	e2:SetOperation(s.sp2op)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e2b)
	local e2c=e2:Clone()
	e2c:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2c)
end
s.listed_series={SET_SHIEN,SET_SIX_SAMURAI,SET_SECRET_SIX_SAMURAI}

--Effect 1: "Six Samurai" monster(s) moved from your GY or Extra Deck to a different place
function s.spcfilter(c,tp)
	return c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_GRAVE|LOCATION_EXTRA)
		and c:GetLocation()~=c:GetPreviousLocation()
		and c:IsType(TYPE_MONSTER)
		and c:IsSetCard(SET_SIX_SAMURAI)
		and not (c:IsLocation(LOCATION_REMOVED) and c:IsFacedown())
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spcfilter,1,nil,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end

--Effect 2: Special Summon 1 "Secret Six Samurai" from Deck with different Attribute from GY monsters
function s.get_gy_attrs(tp)
	local g=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_GRAVE,0,nil,TYPE_MONSTER)
	local att=0
	for tc in aux.Next(g) do
		att=att|tc:GetAttribute()
	end
	return att
end
function s.sp2filter(c,e,tp,att)
	return c:IsSetCard(SET_SECRET_SIX_SAMURAI) and c:IsType(TYPE_MONSTER)
		and (att==0 or (c:GetAttribute()&att)==0)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sp2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local att=s.get_gy_attrs(tp)
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.sp2filter,tp,LOCATION_DECK,0,1,nil,e,tp,att)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.sp2op(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local c=e:GetHandler()
	local att=s.get_gy_attrs(tp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,s.sp2filter,tp,LOCATION_DECK,0,1,1,nil,e,tp,att):GetFirst()
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		--Your opponent gains LP equal to that monster's ATK when it leaves the field
		local e_lp=Effect.CreateEffect(c)
		e_lp:SetDescription(aux.Stringid(id,3)) --str4 in .cdb
		e_lp:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
		e_lp:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
		e_lp:SetCode(EVENT_LEAVE_FIELD_P)
		e_lp:SetOperation(s.lpop)
		e_lp:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e_lp,true)
		Duel.SpecialSummonComplete()
		--Also banish this card (Hidenobi) when it leaves the field
		if c:IsRelateToEffect(e) then
			local e_rm=Effect.CreateEffect(c)
			e_rm:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
			e_rm:SetType(EFFECT_TYPE_SINGLE)
			e_rm:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
			e_rm:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e_rm:SetValue(LOCATION_REMOVED)
			e_rm:SetReset(RESET_EVENT|RESETS_REDIRECT)
			c:RegisterEffect(e_rm,true)
		end
	end
end
function s.lpop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler()
	local atk=tc:GetAttack()
	if atk>0 then
		Duel.Hint(HINT_CARD,0,id)
		Duel.Recover(1-e:GetOwnerPlayer(),atk,REASON_EFFECT)
	end
end