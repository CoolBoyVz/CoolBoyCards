--Celestial Archknight Parshath
local s,id=GetID()
local PARSHATH_SET=SET_PARSHATH or 0x10a
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Can only Special Summon "Celestial Archknight Parshath(s)" once per turn
	c:SetSPSummonOnce(id)
	--Fusion Material: 1 "Parshath" monster + 1 LIGHT monster
	if Fusion and Fusion.AddProcMix then
		Fusion.AddProcMix(c,true,true,aux.FilterBoolFunctionEx(Card.IsSetCard,PARSHATH_SET),aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_LIGHT))
	else
		aux.AddFusionProcMix(c,true,true,aux.FilterBoolFunctionEx(Card.IsSetCard,PARSHATH_SET),aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_LIGHT))
	end
	--Material check: record the highest original ATK among the "Parshath" monster(s) used for Fusion Summon
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_MATERIAL_CHECK)
	e1:SetValue(s.valcheck)
	c:RegisterEffect(e1)
	--Effect 1: Opponent's monsters whose current ATK < that original ATK cannot activate their effects
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,1)
	e2:SetCondition(s.actcon)
	e2:SetValue(s.actlimit)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	--Effect 2: If "The Sanctuary in the Sky" is on the field, cannot be destroyed by battle or card effects
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.indcon)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	local e3b=e3:Clone()
	e3b:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e3b)
	--Effect 3: Once per turn: Reveal 1 LIGHT monster in your hand or target 1 in your GY;
	--Special Summon it in face-up or face-down Defense Position
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
s.listed_series={PARSHATH_SET}
s.listed_names={CARD_SANCTUARY_IN_THE_SKY}

--Record the original ATK of the "Parshath" monster used as Fusion Material
function s.valcheck(e,c)
	local g=c:GetMaterial()
	local max_atk=-1
	for tc in aux.Next(g) do
		if tc:IsSetCard(PARSHATH_SET) then
			local atk=tc:GetTextAttack()
			if atk>max_atk then
				max_atk=atk
			end
		end
	end
	e:SetLabel(max_atk)
end

--Effect 1: Only active while this card was Fusion Summoned and has a recorded "Parshath" material ATK
function s.actcon(e)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) and e:GetLabelObject():GetLabel()>=0
end
function s.actlimit(e,re,tp)
	local rc=re:GetHandler()
	local thresh=e:GetLabelObject():GetLabel()
	return re:IsActiveType(TYPE_MONSTER)
		and rc:IsControler(1-e:GetHandlerPlayer())
		and rc:IsLocation(LOCATION_MZONE)
		and rc:IsFaceup()
		and rc:GetAttack()<thresh
end

--Effect 2: "The Sanctuary in the Sky" is face-up on either player's field
function s.indcon(e)
	return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY_IN_THE_SKY),e:GetHandlerPlayer(),LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end

--Effect 3: Reveal 1 LIGHT monster in hand OR target 1 LIGHT monster in GY; Special Summon in face-up or face-down Defense Position
function s.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_DEFENSE)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
	local b1=Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
	local b2=Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (b1 or b2) end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,HINTMSG_CONFIRM,HINTMSG_SPSUMMON)
	elseif b1 then
		op=0
	else
		op=1
	end
	if op==0 then
		e:SetProperty(0)
		e:SetLabel(0)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
		Duel.ConfirmCards(1-tp,g)
		Duel.ShuffleHand(tp)
		e:SetLabelObject(g:GetFirst())
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_HAND)
	else
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		e:SetLabel(1)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_GRAVE)
	end
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local tc=nil
	if e:GetLabel()==0 then
		tc=e:GetLabelObject()
		if tc and tc:IsLocation(LOCATION_HAND) then
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_DEFENSE)
		end
	else
		tc=Duel.GetFirstTarget()
		if tc and tc:IsRelateToEffect(e) then
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_DEFENSE)
		end
	end
end