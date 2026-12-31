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
	--Effect 3: Once per turn: Banish 1 LIGHT Fairy from your GY, then target 1 card on the field;
	--Destroy that target, then if that card was a Trap card, you can draw 1 card.
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e4:SetCategory(CATEGORY_DESTROY|CATEGORY_DRAW)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetCost(s.descost)
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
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

--Effect 3: Banish 1 LIGHT Fairy from GY as cost, target 1 card on the field, destroy it, then optionally draw 1 if it was a Trap
function s.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_FAIRY) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	if Duel.SetPossibleOperationInfo then
		Duel.SetPossibleOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	end
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		local is_trap=tc:IsType(TYPE_TRAP)
		if Duel.Destroy(tc,REASON_EFFECT)>0 and is_trap
			and Duel.IsPlayerCanDraw(tp,1)
			and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then --str2 in .cdb
			Duel.BreakEffect()
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end